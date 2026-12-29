import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_lines.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../assistant_harness.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  test('un lieu de naissance absent ne laisse pas de trou', () {
    const id = AssistantIdentity(
      gender: 'MALE',
      dateOfBirth: '2012-01-14',
      nationality: 'Congolaise',
    );
    expect(
      AssistantReviewLines.born(l10n, id),
      'Né le 14/01/2012 · Congolaise',
    );
    expect(
      AssistantReviewLines.born(l10n, id.copyWith(birthPlace: 'Kinshasa')),
      'Né le 14/01/2012 à Kinshasa · Congolaise',
    );
  });

  test('l’année précédente dit la moyenne et la réussite', () {
    const p = AssistantPreviousYear(
      schooling: PreviousSchooling.elsewhere,
      schoolName: 'C.S. La Grâce',
      levelName: '5ème primaire',
      rate: 74,
      validated: true,
    );
    expect(
      AssistantReviewLines.previous(l10n, p).replaceAll('\u00A0', ' '),
      'C.S. La Grâce · 5ème primaire · 74 % · réussie',
    );
  });

  testWidgets('360 : « n requis », puis « n à compléter » dans le bandeau', (
    tester,
  ) async {
    final h = AssistantHarness();
    addTearDown(h.cubit.close);
    await h.pump(tester, window: const Size(480, 1800));
    expect(find.text('2 requis'), findsOneWidget);
    h.cubit.updateIdentity(
      const AssistantIdentity(
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        gender: 'MALE',
      ),
    );
    h.cubit.updateTarget(
      const AssistantTarget(
        academicYearId: 'y26',
        levelGroupId: 'pri',
        levelId: 'p6',
        manual: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('requis'), findsNothing);
    expect(find.textContaining(RegExp(r'^\d+ à compléter$')), findsOneWidget);
  });
}
