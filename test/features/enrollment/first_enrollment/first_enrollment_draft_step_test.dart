import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Liste v2.2 (D7, A5) : un brouillon de première inscription reprend dans
/// l'assistant en six écrans ; une réinscription garde le parcours v1.
void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  FirstEnrollmentRow draft(String type, DraftStage? stage) =>
      FirstEnrollmentRow(
        enrollmentId: 'e1',
        studentId: 's1',
        enrollmentType: type,
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        firstName: 'Daniel',
        isFemale: false,
        enrollmentDate: '2026-12-21',
        isDraft: true,
        draftStage: stage,
      );

  test('Identité franchie : Scolarité, étape 2/6', () {
    final (step, total, label) = FirstEnrollmentRowText.draftStep(
      draft('NEW_ENROLLMENT', DraftStage.address),
      l10n,
    );
    expect((step, total, label), (2, 6, 'Scolarité'));
  });

  test('Pièces franchies : Tuteurs, étape 4/6', () {
    final (step, total, label) = FirstEnrollmentRowText.draftStep(
      draft('NEW_ENROLLMENT', DraftStage.attachments),
      l10n,
    );
    expect((step, total), (4, 6));
    expect(label, isNotEmpty);
  });

  test('une réinscription garde les huit étapes du parcours v1', () {
    final (_, total, _) = FirstEnrollmentRowText.draftStep(
      draft('RE_ENROLLMENT', DraftStage.address),
      l10n,
    );
    expect(total, 8);
  });
}
