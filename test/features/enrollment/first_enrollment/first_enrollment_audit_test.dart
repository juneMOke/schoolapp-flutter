import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_document_error.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

import 'first_enrollment_fixtures.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('fr'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

/// Les critères d'acceptation de la spec qui ne vivent pas ailleurs.
void main() {
  test('A2 — effacer la puce Dossier revient à « Tous les élèves »', () {
    final chips = firstEnrollmentChips(
      const FirstEnrollmentQuery(list: FirstEnrollmentList.incomplete),
      demoGroups,
      AppLocalizationsFr(),
    );
    final dossier = chips.single;
    expect(dossier.label, startsWith('Dossier'));
    expect(dossier.without.list, FirstEnrollmentList.all);
    expect(dossier.without.missing, isNull);
  });

  test('puce Cycle : un nom qui commence par « Cycle » ne le répète pas', () {
    final groups = [
      const SchoolLevelGroupBundle(
        group: SchoolLevelGroup(
          id: 'p',
          name: 'Cycle Primaire',
          code: 'p',
          displayOrder: 0,
        ),
        levels: [],
      ),
    ];
    final fr = AppLocalizationsFr();
    final label = firstEnrollmentChips(
      const FirstEnrollmentQuery(cycleId: 'p'),
      groups,
      fr,
    ).single.label;
    expect(label, 'Cycle Primaire');
    final level = firstEnrollmentChips(
      const FirstEnrollmentQuery(levelId: 'p0'),
      demoGroups,
      fr,
    ).single.label;
    expect(level, fr.feChip(fr.feLevel, '1ère primaire'));
  });

  group('A11 — erreurs d’un document', () {
    testWidgets('accès refusé : « Contacter l’administrateur » seul', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FirstEnrollmentDocumentError(
            failure: const UnauthorizedFailure('403'),
            onRetry: () {},
          ),
        ),
      );
      expect(find.text('Accès refusé'), findsOneWidget);
      expect(find.text('Contacter l\'administrateur'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
    });

    testWidgets('un lot refusé nomme ses dossiers, sans relance', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FirstEnrollmentDocumentError(
            failure: const EnrollmentSheetsRefusedFailure(['e2']),
            onRetry: () {},
            namesOf: (ids) => ids.map((_) => 'KABONGO Esther').join(', '),
          ),
        ),
      );
      expect(find.textContaining('KABONGO Esther'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
    });

    testWidgets('un rendu déjà en cours invite à patienter (429)', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpWidget(
        _app(
          FirstEnrollmentDocumentError(
            failure: const TooManyRequestsFailure(),
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.text('Un document est déjà en préparation'), findsOneWidget);
      await tester.tap(find.text('Réessayer'));
      expect(retried, isTrue);
    });
  });
}
