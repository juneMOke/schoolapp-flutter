import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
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
    // Sans choix, la maquette rassure : rien n'oblige à savoir.
    expect(find.textContaining('Vous ne savez pas ?'), findsOneWidget);
    // Laisse partir l'enregistrement différé du brouillon.
    await tester.pump(const Duration(seconds: 1));
    verify(
      () => h.probe(
        typed: any(named: 'typed'),
        studentId: 's1',
        enrollmentId: 'e1',
        academicYearId: any(named: 'academicYearId'),
        familyNames: any(named: 'familyNames'),
      ),
    ).called(1);
  });

  testWidgets('un élève connu : la fenêtre de doublon retient sur Identité', (
    tester,
  ) async {
    final h = AssistantHarness();
    when(
      () => h.repo.markNotDuplicate(any()),
    ).thenAnswer((_) async => const Right(unit));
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
    expect(
      find.text('Cet élève est peut-être déjà enregistré'),
      findsOneWidget,
    );
    // Un seul candidat : déplié d'office, la comparaison est là.
    expect(find.text('Dossier existant'), findsOneWidget);
    await tester.tap(find.text('Ce n’est pas le même élève : continuer'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // §4c : retenu sur le brouillon, puis l'écran 2.
    verify(() => h.repo.markNotDuplicate('e1')).called(1);
    expect(h.cubit.state.current, AssistantScreen.schooling);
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
          familyNames: true,
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('« C’est lui » : la saisie part, et le message le dit', (
    tester,
  ) async {
    final h = AssistantHarness();
    final discarder = _Discarder();
    when(
      () => discarder.discard(any()),
    ).thenAnswer((_) async => const Right(true));
    getIt.registerFactory<EnrollmentDraftDiscarder>(() => discarder);
    addTearDown(() => getIt.unregister<EnrollmentDraftDiscarder>());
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
          enrollmentId: 'eOld',
          identity: EnrollmentIdentity(
            lastName: 'Kabongo',
            firstName: 'Daniel',
            surname: 'Mwamba',
            dateOfBirth: '2012-01-14',
          ),
          source: EnrollmentDuplicateSource.currentYearDossier,
          level: EnrollmentDuplicateLevel.certain,
        ),
      ]),
    );
    await h.pump(tester);
    h.cubit.updateIdentity(_kd);
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('C’est lui : ouvrir son dossier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C’est lui : ouvrir son dossier'));
    // La fenêtre se ferme (animation), puis l'écriture et l'effacement.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    verify(() => discarder.discard('e1')).called(1);
    expect(
      find.text('Votre saisie est abandonnée : son dossier existant s’ouvre.'),
      findsOneWidget,
    );
  });
}

class _Discarder extends Mock implements EnrollmentDraftDiscarder {}
