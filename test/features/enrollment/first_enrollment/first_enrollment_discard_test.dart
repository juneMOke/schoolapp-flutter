import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/fe_discard_draft_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'first_enrollment_fixtures.dart';
import 'first_enrollment_harness.dart';

const _drafts = FirstEnrollmentQuery(list: FirstEnrollmentList.drafts);

/// R15 · I16 · A18 (v2.2) : supprimer un brouillon.
void main() {
  group('la corbeille', () {
    late FirstEnrollmentHarness h;
    setUp(() => h = FirstEnrollmentHarness());
    tearDown(() => h.dispose());

    testWidgets('sur un brouillon local, à côté de « Reprendre »', (
      tester,
    ) async {
      await h.pump(tester, window: const Size(1280, 3000), query: _drafts);
      final trash = find.byTooltip('Supprimer ce brouillon');
      expect(trash, findsWidgets);
      expect(trash.evaluate().length, find.text('Reprendre').evaluate().length);
      await tester.tap(trash.first);
      await tester.pump();
      expect(h.discarded, hasLength(1));
      expect(h.discarded.single.isDraft, isTrue);
    });

    testWidgets('jamais sans le droit d’inscrire', (tester) async {
      await h.pump(
        tester,
        window: const Size(1280, 3000),
        query: _drafts,
        rights: const FirstEnrollmentRights(
          canEnroll: false,
          canSuspend: true,
          canPrint: true,
        ),
      );
      expect(find.byTooltip('Supprimer ce brouillon'), findsNothing);
    });

    testWidgets(
      'jamais sur un brouillon déjà connu du serveur, ni un inscrit',
      (tester) async {
        final rows = [
          for (final r in demoRows())
            if (r.isDraft) _synced(r) else r,
        ];
        await h.pump(tester, window: const Size(1280, 3000), rows: rows);
        expect(find.byTooltip('Supprimer ce brouillon'), findsNothing);
      },
    );
  });

  group('la fenêtre', () {
    final row = demoRows().firstWhere((r) => r.isDraft);

    Future<void> open(
      WidgetTester tester,
      Future<Either<Failure, bool>> Function(String) discard,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(1280, 800),
              disableAnimations: true,
            ),
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => FeDiscardDraftDialog.show(
                  context,
                  row: row,
                  discard: discard,
                ),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('dit ce qui part et que rien n’est facturé', (tester) async {
      await open(tester, (_) async => const Right(true));
      expect(find.text('Supprimer ce brouillon ?'), findsOneWidget);
      expect(
        find.textContaining('identité, adresse, tuteurs et pièces jointes'),
        findsOneWidget,
      );
      expect(find.textContaining('rien n’est facturé'), findsOneWidget);
      expect(find.text('Garder le brouillon'), findsOneWidget);
    });

    testWidgets('« Supprimer le brouillon » efface et ferme', (tester) async {
      final asked = <String>[];
      await open(tester, (id) async {
        asked.add(id);
        return const Right(true);
      });
      await tester.tap(find.text('Supprimer le brouillon'));
      await tester.pumpAndSettle();
      expect(asked, [row.enrollmentId]);
      expect(find.text('Supprimer ce brouillon ?'), findsNothing);
    });

    testWidgets('plus rien à effacer ⇒ ferme sans annoncer de suppression', (
      tester,
    ) async {
      FeDiscardResult? got;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => got = await FeDiscardDraftDialog.show(
                context,
                row: row,
                discard: (_) async => const Right(false),
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer le brouillon'));
      await tester.pumpAndSettle();
      expect(got, FeDiscardResult.gone);
    });

    testWidgets('un échec garde la fenêtre et le dit', (tester) async {
      await open(tester, (_) async => const Left(StorageFailure('disque')));
      await tester.tap(find.text('Supprimer le brouillon'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer ce brouillon ?'), findsOneWidget);
      expect(
        find.text('Le brouillon n’a pas pu être supprimé. Réessayez.'),
        findsOneWidget,
      );
    });

    testWidgets('« Garder le brouillon » ferme sans rien effacer', (
      tester,
    ) async {
      var called = false;
      await open(tester, (_) async {
        called = true;
        return const Right(true);
      });
      await tester.tap(find.text('Garder le brouillon'));
      await tester.pumpAndSettle();
      expect(called, isFalse);
      expect(find.text('Supprimer ce brouillon ?'), findsNothing);
    });
  });
}

FirstEnrollmentRow _synced(FirstEnrollmentRow r) => FirstEnrollmentRow(
  enrollmentId: r.enrollmentId,
  studentId: r.studentId,
  enrollmentType: r.enrollmentType,
  lastName: r.lastName,
  surname: r.surname,
  firstName: r.firstName,
  isFemale: r.isFemale,
  enrollmentDate: r.enrollmentDate,
  isDraft: true,
  draftStage: r.draftStage,
);
