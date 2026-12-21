import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';

import '../../assistant_harness.dart';

const _kd = AssistantIdentity(
  lastName: 'Kabongo',
  surname: 'Mwamba',
  firstName: 'Daniel',
  dateOfBirth: '2012-01-14',
  birthPlace: 'Kinshasa',
  nationality: 'Congolaise (R.D. Congo)',
  gender: 'MALE',
);

void main() {
  testWidgets('identité complète sans doublon : Continuer passe à Adresse', (
    tester,
  ) async {
    final h = AssistantHarness();
    await h.pump(tester);
    h.cubit.updateIdentity(_kd);
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    // L'étape Adresse charge son catalogue (vraie E/S) : pas de settle.
    await tester.pump();
    await tester.pump();
    expect(h.cubit.state.current, AssistantScreen.schooling);
    // Laisse partir l'enregistrement différé du brouillon.
    await tester.pump(const Duration(seconds: 1));
    verify(
      () => h.probe(
        typed: any(named: 'typed'),
        studentId: 's1',
        enrollmentId: 'e1',
        academicYearId: any(named: 'academicYearId'),
      ),
    ).called(1);
  });

  testWidgets('un élève connu : la fenêtre de doublon retient sur Identité', (
    tester,
  ) async {
    final h = AssistantHarness();
    when(
      () => h.probe(
        typed: any(named: 'typed'),
        studentId: any(named: 'studentId'),
        enrollmentId: any(named: 'enrollmentId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenAnswer(
      (_) async => const Right([
        EnrollmentDuplicateCandidate(
          studentId: 'old',
          identity: EnrollmentIdentity(
            lastName: 'Kabongo',
            firstName: 'Daniel',
            surname: 'Mwamba',
            dateOfBirth: '2012-01-14',
          ),
          source: EnrollmentDuplicateSource.previousYearCohort,
          level: EnrollmentDuplicateLevel.certain,
        ),
      ]),
    );
    await h.pump(tester);
    h.cubit.updateIdentity(_kd);
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.current, AssistantScreen.identity);
    expect(find.text('Cet élève existe peut-être déjà'), findsOneWidget);
  });

  testWidgets(
    'le crochet de l\'Identité part avec elle : Continuer avance sur Adresse',
    (tester) async {
      final h = AssistantHarness();
      await h.pump(tester);
      h.cubit.updateIdentity(_kd);
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      await tester.pump();
      expect(h.cubit.state.current, AssistantScreen.schooling);
      // Laisse l'étape précédente se démonter (transition de carte).
      await tester.pump(const Duration(seconds: 1));
      // Scolarité sans classe : « Continuer » refuse, sans repasser par la
      // sonde de l'Identité.
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      await tester.pump();
      expect(h.cubit.state.current, AssistantScreen.schooling);
      verify(
        () => h.probe(
          typed: any(named: 'typed'),
          studentId: any(named: 'studentId'),
          enrollmentId: any(named: 'enrollmentId'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
