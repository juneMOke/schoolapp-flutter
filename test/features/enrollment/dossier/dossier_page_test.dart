import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_action_bars.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/history/dossier_history.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_fee_parts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/states/dossier_states.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/todo/dossier_todo_box.dart';

import 'dossier_fixtures.dart';
import 'dossier_harness.dart';

const _nbsp = ' ';

void main() {
  setUpAll(() => registerFallbackValue(const AcademicYearContextRequested()));

  testWidgets('demande elle-même le contexte d’année (I1)', (tester) async {
    final h = DossierHarness(benoit());
    await h.pump(tester);
    verify(() => h.year.add(const AcademicYearContextRequested())).called(1);
    await h.dispose(tester);
  });

  group('statut et « À compléter »', () {
    testWidgets('complet : pastille verte, pas d’encadré', (tester) async {
      final h = DossierHarness(benoit());
      await h.pump(tester);
      expect(find.text('Inscrit · dossier complet'), findsOneWidget);
      expect(find.byType(DossierTodoBox), findsNothing);
      await h.dispose(tester);
    });

    testWidgets('à compléter : une ligne par manque, tuteur d’abord, qui '
        'ouvre la section', (tester) async {
      final h = DossierHarness(benedicte());
      await h.pump(tester);
      expect(find.text('Inscrit — à compléter'), findsOneWidget);
      final rows = find.descendant(
        of: find.byType(DossierTodoBox),
        matching: find.textContaining(
          RegExp(r'^(Ajouter un tuteur|Compléter)'),
        ),
      );
      expect(rows, findsNWidgets(2));
      expect(
        tester.getTopLeft(rows.first).dy,
        lessThan(tester.getTopLeft(rows.last).dy),
      );
      expect((tester.widget<Text>(rows.first)).data, 'Ajouter un tuteur');
      await tester.tap(rows.first);
      await tester.pumpAndSettle();
      expect(h.edited, [DossierSection.guardians]);
      await h.dispose(tester);
    });

    testWidgets('sans droit d’écriture : l’encadré reste, sans lignes ni '
        '« Modifier »', (tester) async {
      final h = DossierHarness(benedicte());
      await h.pump(tester, rights: DossierRights.readOnly);
      expect(find.byType(DossierTodoBox), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DossierTodoBox),
          matching: find.text('Ajouter un tuteur'),
        ),
        findsNothing,
      );
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Modifier le dossier'), findsNothing);
      expect(find.text('Désactiver l’élève'), findsNothing);
      await h.dispose(tester);
    });

    testWidgets('désactivé : bandeau daté, pas d’encadré', (tester) async {
      final h = DossierHarness(ruth());
      await h.pump(tester);
      expect(find.text('Désactivé'), findsWidgets);
      expect(
        find.textContaining('Désactivé depuis le 2 octobre 2026'),
        findsOneWidget,
      );
      expect(find.text('Réactiver'), findsOneWidget);
      expect(find.byType(DossierTodoBox), findsNothing);
      await h.dispose(tester);
    });
  });

  testWidgets('sections vides : états en pointillés', (tester) async {
    final h = DossierHarness(benedicte());
    await h.pump(tester);
    expect(find.text('Ajouter la commune et le quartier'), findsOneWidget);
    expect(find.text('Première scolarisation'), findsOneWidget);
    expect(find.text('non fournie'), findsNWidgets(3));
    await h.dispose(tester);
  });

  group('frais', () {
    testWidgets('pastilles par ligne et totaux de l’année', (tester) async {
      final h = DossierHarness(benoit());
      await h.pump(tester);
      expect(find.byType(DossierFeePill), findsNWidgets(6));
      expect(find.text('Payé'), findsWidgets);
      expect(find.text('Partiel'), findsOneWidget);
      expect(find.text('463$_nbsp\$'), findsWidgets);
      expect(find.text('347$_nbsp\$'), findsWidgets);
      await h.dispose(tester);
    });

    testWidgets('une bande par devise, jamais additionnées', (tester) async {
      final usd = dossierFees([('Minerval', 100, 40)]);
      final fees = DossierFees(
        available: true,
        lines: [
          ...usd.lines,
          const DossierFeeLine(
            chargeId: 'cdf',
            label: 'Bus',
            currency: 'CDF',
            expectedCents: 5000000,
            paidCents: 0,
          ),
        ],
        totals: [
          ...usd.totals,
          const DossierFeeTotal(
            currency: 'CDF',
            expectedCents: 5000000,
            paidCents: 0,
          ),
        ],
      );
      final h = DossierHarness(benoit(fees: fees));
      await h.pump(tester);
      expect(find.byType(DossierFeeBand), findsNWidgets(2));
      expect(find.text('À payer'), findsOneWidget);
      await h.dispose(tester);
    });

    testWidgets('barème indisponible : message et « Réessayer »', (
      tester,
    ) async {
      final h = DossierHarness(
        benoit(fees: const DossierFees(available: false)),
      );
      await h.pump(tester);
      // Le repère de la carte et la section le disent tous deux.
      expect(find.text('Barème non disponible'), findsNWidgets(2));
      expect(find.text('Réessayer'), findsOneWidget);
      await h.dispose(tester);
    });
  });

  testWidgets('historique : dans l’ordre reçu, textes de la spec', (
    tester,
  ) async {
    final h = DossierHarness(ruth());
    await h.pump(tester);
    final history = find.byType(DossierHistory);
    final deactivated = find.descendant(
      of: history,
      matching: find.text('Élève désactivé'),
    );
    final confirmed = find.descendant(
      of: history,
      matching: find.text('Inscription confirmée'),
    );
    expect(deactivated, findsOneWidget);
    expect(confirmed, findsOneWidget);
    expect(
      tester.getTopLeft(deactivated).dy,
      lessThan(tester.getTopLeft(confirmed).dy),
    );
    expect(
      find.descendant(
        of: history,
        matching: find.text('4 septembre 2026 à 9h45 · Moke Junior'),
      ),
      findsOneWidget,
    );
    await h.dispose(tester);
  });

  group('formats', () {
    testWidgets('téléphone : barre basse, pas de colonne', (tester) async {
      final h = DossierHarness(benoit());
      await h.pump(tester, window: const Size(360, 740));
      expect(find.byType(DossierBottomBar), findsOneWidget);
      expect(find.byType(DossierActionsPanel), findsNothing);
      expect(tester.takeException(), isNull);
      await h.dispose(tester);
    });

    testWidgets('360 texte ×1,3 : rien ne déborde', (tester) async {
      final h = DossierHarness(benedicte());
      await h.pump(tester, window: const Size(360, 740), textScale: 1.3);
      expect(tester.takeException(), isNull);
      await h.dispose(tester);
    });

    testWidgets('dès 976 : colonne d’actions, pas de barre basse', (
      tester,
    ) async {
      final h = DossierHarness(benoit());
      await h.pump(tester, window: const Size(1280, 800));
      expect(find.byType(DossierActionsPanel), findsOneWidget);
      expect(find.byType(DossierBottomBar), findsNothing);
      expect(find.text('Modifier le dossier'), findsOneWidget);
      await tester.tap(find.text('Modifier le dossier'));
      expect(h.editAll, 1);
      await h.dispose(tester);
    });
  });

  group('chargement', () {
    testWidgets('fantômes au-delà de 150 ms, puis le dossier', (tester) async {
      final h = DossierHarness(benoit());
      h.repo.gate = Completer<void>();
      await h.pump(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DossierSkeleton), findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DossierSkeleton), findsOneWidget);
      h.repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(DossierSkeleton), findsNothing);
      expect(find.text('Inscrit · dossier complet'), findsOneWidget);
      await h.dispose(tester);
    });

    testWidgets('erreur : « Réessayer » relit le dossier', (tester) async {
      final h = DossierHarness(benoit());
      h.repo.result = const Left(NetworkFailure());
      await h.pump(tester);
      expect(find.byType(DossierErrorState), findsOneWidget);
      h.repo.result = Right(benoit());
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('Inscrit · dossier complet'), findsOneWidget);
      await h.dispose(tester);
    });
  });

  test('un autre dossier est une autre page : la clé suit l\'inscription', () {
    final benoit = DossierPage(enrollmentId: 'e1');
    final daniel = DossierPage(enrollmentId: 'e2');
    expect(Widget.canUpdate(benoit, daniel), isFalse);
    expect(Widget.canUpdate(benoit, DossierPage(enrollmentId: 'e1')), isTrue);
  });
}
