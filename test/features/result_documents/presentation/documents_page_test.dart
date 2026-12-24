import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_detail_dialog.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_files_dialog.dart';

import '../../../test_helpers/reference_formats.dart';
import 'documents_demo.dart';
import 'documents_harness.dart';

void main() {
  late DocumentsHarness h;
  setUp(() => h = DocumentsHarness()..setUp());
  tearDown(() => h.tearDown());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final format in kReferenceFormats) {
    testWidgets('Générer tient sans débordement — $format', (tester) async {
      await h.pump(
        tester,
        query: 'document=evolution&perimetre=eleve&id=$roomA&eleve=$emmanuel',
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Quel document ?'), findsOneWidget);
      expect(find.text('Générer 160 pages'), findsOneWidget);
    });

    testWidgets('l’historique et son détail tiennent — $format', (
      tester,
    ) async {
      await h.pump(
        tester,
        query: 'onglet=historique',
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Bulletins · 2ème trimestre'));
      expect(find.byType(DocumentsDetailDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('un choix entre dans l’adresse et relit l’aperçu', (
    tester,
  ) async {
    await h.pump(tester);
    expect(h.repository.previews.single.cibleKey, t2);
    await tap(tester, find.text('Classement'));
    expect(h.address['document'], 'classement');
    await tap(tester, find.text('Une classe'));
    expect(h.address['perimetre'], 'classe');
    expect(h.repository.previews.last.kind, ResultDocumentKind.classement);
    expect(h.repository.previews.last.scope, ResultDocumentScope.classroom);
    // Le classement n'a pas d'ordre à choisir.
    expect(find.text('Ordre des élèves'), findsNothing);
  });

  testWidgets('une suggestion remplit les trois choix', (tester) async {
    await h.pump(tester, query: 'document=prix');
    await tap(tester, find.text('Bulletins de P4'));
    final asked = h.repository.previews.last;
    expect(asked.kind, ResultDocumentKind.bulletins);
    expect(asked.scope, ResultDocumentScope.school);
    expect(asked.cibleKey, p4);
  });

  testWidgets('générer, suivre, puis retrouver la ligne', (tester) async {
    h.repository.tracking = [Right(demoDocument(50, mine: true))];
    await h.pump(tester);
    final reads = h.repository.filters.length;
    await tester.ensureVisible(find.text('Générer 160 pages'));
    await tester.tap(find.text('Générer 160 pages'));
    await tester.pump();
    expect(find.text('Génération…'), findsOneWidget);
    expect(find.text('Générer 160 pages'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Prêt · ajouté aux documents générés'), findsOneWidget);
    expect(h.repository.filters.length, greaterThan(reads));
    await tap(tester, find.text('Voir l’historique'));
    expect(h.address['onglet'], 'historique');
  });

  testWidgets('sans aperçu, rien ne se génère', (tester) async {
    h.repository.previewFailure = const NetworkFailure('x');
    await h.pump(tester);
    await tap(tester, find.text('Générer le document'));
    expect(h.repository.generated, isEmpty);
    h.repository.previewFailure = null;
    await tap(tester, find.text('Réessayer'));
    expect(find.text('Générer 160 pages'), findsOneWidget);
  });

  testWidgets('déjà généré en définitif : rouvrir, pas refaire', (
    tester,
  ) async {
    h.repository.previewAnswer = demoPreview(provisional: 0, existing: uid(9));
    await h.pump(tester);
    expect(find.text('Déjà généré le 2 avril 2027'), findsOneWidget);
    expect(find.text('Générer 160 pages'), findsNothing);
    expect(find.text('Rouvrir le document'), findsOneWidget);
  });

  testWidgets('une génération en cours est reprise à l’ouverture', (
    tester,
  ) async {
    h.repository
      ..historyAnswer = demoHistory(running: 'g1')
      ..tracking = [
        Right(demoDocument(50, status: 'EN_COURS', value: null, done: 6)),
      ];
    await h.pump(tester, settle: false);
    expect(h.repository.followed, contains('g1'));
    expect(find.text('6 / 18 classes'), findsOneWidget);
    expect(
      find.textContaining('Une génération est déjà en cours'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('régénérer depuis l’historique relance le même choix', (
    tester,
  ) async {
    await h.pump(tester, query: 'onglet=historique');
    await tap(tester, find.text('Feuille de cotes · 2ème période'));
    await tester.tap(find.text('Régénérer'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final (choice, _) = h.repository.generated.single;
    expect(choice.kind, ResultDocumentKind.cotes);
    expect(choice.scopeId, roomA);
    expect(choice.cibleKey, 'TRIMESTER:SOUS_PERIODE:2');
    expect(h.address['onglet'], isNull);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('une partie d’un document renvoie à son écran', (tester) async {
    await h.pump(tester, query: 'onglet=historique');
    await tap(tester, find.text('Prix · 1er trimestre · Prix par branche'));
    expect(find.text('Régénérer'), findsNothing);
    expect(find.text('Ouvrir l’écran d’origine'), findsOneWidget);
  });

  testWidgets('filtre et recherche partent au serveur', (tester) async {
    await h.pump(tester, query: 'onglet=historique');
    await tester.enterText(find.byType(TextField), '7e');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(h.repository.filters.last.$1.search, '7e');
    await tap(tester, find.text('Tous les documents'));
    await tap(tester, find.text('À régénérer (2)').last);
    expect(h.repository.filters.last.$1.outdatedOnly, isTrue);
    expect(h.repository.filters.last.$1.search, '7e');
  });

  testWidgets('un fichier par classe : on choisit lequel ouvrir', (
    tester,
  ) async {
    h.repository.tracking = [Right(demoDocument(1, files: 3))];
    await h.pump(tester, query: 'onglet=historique');
    await tap(tester, find.text('Bulletins · 2ème trimestre'));
    await tester.tap(find.text('Voir les 10 pages'));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentsFilesDialog), findsOneWidget);
    expect(h.repository.opened, isEmpty);
    h.repository.fileFailure = const NetworkFailure('x');
    await tap(tester, find.text('Bulletins-2e.pdf'));
    expect(h.repository.opened.single.$2, 2);
  });

  testWidgets('aucune période commencée : rien à imprimer', (tester) async {
    h.frise.proclamationAnswer = demoFrise(nothing: true);
    await h.pump(tester);
    expect(find.text('Rien à imprimer pour l’instant'), findsOneWidget);
    expect(h.repository.previews, isEmpty);
  });

  testWidgets('réduire les animations : la page et la génération tiennent', (
    tester,
  ) async {
    h.repository.tracking = [Right(demoDocument(50))];
    await h.pump(tester, reduceMotion: true);
    await tap(tester, find.text('Générer 160 pages'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Prêt · ajouté aux documents générés'), findsOneWidget);
  });
}
