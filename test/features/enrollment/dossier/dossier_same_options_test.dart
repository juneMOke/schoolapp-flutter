import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_gender_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_fields.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';

import 'dossier_edit_harness.dart';
import 'dossier_fixtures.dart';

/// La modification du dossier offre les choix de l'assistant : « Déjà chez
/// nous », le genre en bleu ou bordeaux.
class _MockSchool extends MockCubit<SchoolIdentityState>
    implements SchoolIdentityCubit {}

DossierView _former(EnrollmentType type) {
  final v = benoit();
  return DossierView(
    detail: LocalEnrollmentDetail(
      enrollment: LocalEnrollment(
        id: 'e-former',
        studentId: 's-benoit',
        enrollmentType: type,
        status: OfflineEnrollmentStatus.completed,
        academicYearId: 'y26',
        schoolLevelId: 'p6',
        schoolLevelGroupId: 'pri',
        enrollmentDate: '2026-09-05',
        previousSchoolName: 'Notre école',
        formerStudent: true,
        syncState: SyncState.synced,
      ),
      student: v.detail.student,
      parents: v.detail.parents,
    ),
    firstSchooling: false,
    gaps: const [],
  );
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await DossierEditHarness.settle(tester);
}

void main() {
  _MockSchool school() {
    final cubit = _MockSchool();
    whenListen(
      cubit,
      const Stream<SchoolIdentityState>.empty(),
      initialState: const SchoolIdentityState(
        school: School(id: 'x', name: 'Notre école'),
      ),
    );
    return cubit;
  }

  testWidgets('« Déjà chez nous » : le nom de notre école, l’année à la main', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit(), school: school());
    await h.pump(tester);
    await h.tapEdit(tester, 'Scolarité');
    for (final t in [
      'Déjà chez nous',
      'Dans une autre école',
      'Première scolarisation',
    ]) {
      expect(find.text(t), findsOneWidget);
    }
    await _tap(tester, 'Déjà chez nous');
    expect(
      tester
          .widget<AssistantPreviousFields>(find.byType(AssistantPreviousFields))
          .ourSchool,
      isTrue,
    );
    await _tap(tester, 'Enregistrer');
    final p = h.repo.saves.single.previousYear;
    expect(h.repo.saves.single.sections, {DossierSection.schooling});
    expect(p.schooling, PreviousSchooling.ourSchool);
    expect(p.schoolName, 'Notre école');
    await h.dispose(tester);
  });

  testWidgets('un ancien élève rouvre « Déjà chez nous », sans rien de '
      'modifié ; une réinscription ne change pas de choix', (tester) async {
    final h = DossierEditHarness(_former(EnrollmentType.reEnrollment));
    await h.pump(tester);
    await h.tapEdit(tester, 'Scolarité');
    expect(h.edit.state.previousYear.schooling, PreviousSchooling.ourSchool);
    expect(h.edit.state.hasChanges, isFalse);
    expect(find.textContaining('Réinscription : '), findsOneWidget);
    await _tap(tester, 'Dans une autre école');
    expect(h.edit.state.previousYear.schooling, PreviousSchooling.ourSchool);
    await h.dispose(tester);
  });

  testWidgets('hors réinscription, l’ancien élève peut changer de choix', (
    tester,
  ) async {
    final h = DossierEditHarness(_former(EnrollmentType.newEnrollment));
    await h.pump(tester);
    await h.tapEdit(tester, 'Scolarité');
    await _tap(tester, 'Dans une autre école');
    final p = h.edit.state.previousYear;
    expect(p.schooling, PreviousSchooling.elsewhere);
    // Notre nom ne devient pas celui d'une autre école.
    expect(p.schoolName, isEmpty);
    await h.dispose(tester);
  });

  testWidgets(
    'genre : bordeaux pour Féminin, sans « Ancien élève » en double',
    (tester) async {
      final h = DossierEditHarness(benoit());
      await h.pump(tester);
      await h.tapEdit(tester, 'Identité de l’élève');
      expect(find.textContaining('Ancien élève de l'), findsNothing);
      await _tap(tester, 'Féminin');
      expect(h.edit.state.identity.gender, 'FEMALE');
      final fills = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(AssistantGenderField),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.color);
      expect(fills, contains(AppColors.enrollmentStatsFemale));
      await h.dispose(tester);
    },
  );
}
