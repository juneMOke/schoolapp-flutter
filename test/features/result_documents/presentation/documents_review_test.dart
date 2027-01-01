import 'package:dartz/dartz.dart';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';

import 'documents_demo.dart';
import 'documents_harness.dart';

/// Les défauts trouvés par la revue adversariale de la page Documents v2.
void main() {
  group('la page', () {
    late DocumentsHarness h;
    setUp(() => h = DocumentsHarness()..setUp());
    tearDown(() => h.tearDown());

    final running = demoDocument(
      50,
      status: 'EN_COURS',
      value: null,
      done: 6,
      mine: true,
    );
    final broken = {
      ...demoDocument(50, status: 'ECHOUEE', value: null, mine: true),
      'code': 'DOCUMENT_INTERRUPTED',
    };

    Future<void> generate(WidgetTester tester) async {
      final button = find.text('Générer 160 pages');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('la colonne descendue garde son bouton actif', (tester) async {
      await h.pump(tester, size: const Size(1280, 800));
      final scroll = tester.state<ScrollableState>(
        find
            .ancestor(
              of: find.text('Quel document ?'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      scroll.position.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final button = find.text('Générer 160 pages');
      expect(button.hitTestable(), findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      expect(h.repository.generated, hasLength(1));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('un échec se dit même après un autre choix, avec son nom', (
      tester,
    ) async {
      h.repository.tracking = [Right(broken)];
      await h.pump(tester);
      await generate(tester);
      await tester.ensureVisible(find.text('Classement'));
      await tester.tap(find.text('Classement'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('En cours : Bulletins'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp('Bulletins.*a été interrompue')),
        findsOneWidget,
      );
      await tester.tap(find.text('Palmarès').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('a été interrompue'), findsNothing);
    });

    testWidgets('ma génération reprise à l’ouverture dit son échec', (
      tester,
    ) async {
      h.repository
        ..historyAnswer = demoHistory(running: 'g1')
        ..tracking = [Right(running), Right(broken)];
      await h.pump(tester, settle: false);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('a été interrompue'), findsOneWidget);
    });

    testWidgets('l’échec d’un autre poste n’est pas le mien', (tester) async {
      h.repository
        ..generation = [const Left(ResultDocumentRunningFailure('autre'))]
        ..tracking = [
          Right({...running, 'parMoi': false}),
          Right({...broken, 'parMoi': false}),
        ];
      await h.pump(tester);
      await generate(tester);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('a été interrompue'), findsNothing);
      expect(find.textContaining('la vôtre peut partir'), findsOneWidget);
      expect(find.text('Générer 160 pages'), findsOneWidget);
    });

    testWidgets('changer de choix puis revenir rend « Générer »', (
      tester,
    ) async {
      h.repository.tracking = [Right(demoDocument(50, mine: true))];
      await h.pump(tester);
      await generate(tester);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Prêt · ajouté aux documents générés'), findsOneWidget);
      for (final kind in ['Classement', 'Bulletins']) {
        await tester.tap(find.text(kind).first);
        await tester.pumpAndSettle();
      }
      expect(find.text('Générer 160 pages'), findsOneWidget);
    });

    testWidgets('trois bascules rapides d’onglet', (tester) async {
      await h.pump(tester);
      for (final tab in ['Déjà générés', 'Générer', 'Déjà générés']) {
        await tester.tap(find.text(tab).first);
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('une suite illisible se dit sous les lignes', (tester) async {
      await h.pump(tester, query: 'onglet=historique');
      h.repository.historyFailure = const NetworkFailure('x');
      await tester.sendKeyEvent(LogicalKeyboardKey.f5);
      await tester.pumpAndSettle();
      expect(find.text('Bulletins · 2ème trimestre'), findsOneWidget);
      expect(find.textContaining('Pas de connexion'), findsOneWidget);
    });
  });

  group('les choix', () {
    DocumentsChoices choices({
      List<OfflineClassroom> rooms = const [],
      bool mixed = false,
    }) {
      SchoolLevelGroupBundle cycle(String id, String level) =>
          SchoolLevelGroupBundle(
            group: SchoolLevelGroup(id: id, name: id, code: id),
            levels: [
              SchoolLevel(
                id: level,
                name: level,
                code: level,
                displayOrder: 1,
                splitIntoClassrooms: true,
              ),
            ],
          );
      final frise = PalmaresV1Wire.proclamation(demoFrise()).frises.single;
      return DocumentsChoices(
        frises: [frise, if (mixed) frise],
        catalog: ResultsScopeCatalog.of(
          AcademicYearContext(
            academicYear: const AcademicYear(
              id: 'y1',
              name: '2026-2027',
              current: true,
            ),
            schoolLevelGroups: [cycle('maternelle', 'm1'), cycle('pri', 'p1')],
          ),
          rooms,
        ),
      );
    }

    test('prix à rythmes mêlés : l’année seulement', () {
      const asked = ResultDocumentChoice(
        kind: ResultDocumentKind.prix,
        cibleKey: t2,
      );
      expect(choices(mixed: true).settle(asked).cibleKey, 'TRIMESTER:ANNEE');
      expect(choices().settle(asked).cibleKey, t2);
    });

    test('un premier cycle sans classe est sauté', () {
      final c = choices(
        rooms: const [
          OfflineClassroom(
            id: 'r1',
            academicYearId: 'y1',
            schoolLevelId: 'p1',
            name: '1ère A',
          ),
        ],
      );
      expect(c.cycles.map((x) => x.id), ['pri']);
      final scoped = c.scoped(
        const ResultDocumentChoice(cibleKey: t2),
        ResultDocumentScope.classroom,
      );
      expect(scoped.scopeId, 'r1');
    });
  });

  test('une demande retrouvée en cours ne garde pas son identifiant', () {
    fakeAsync((async) {
      const choice = ResultDocumentChoice(cibleKey: t2);
      final repository = FakeDocumentsRepository()
        ..generation = [const Left(NetworkFailure('x')), Right(demoDocument(1))]
        ..tracking = [
          Right({...demoDocument(50), 'id': 'id-1'}),
        ];
      final cubit = DocumentGenerationCubit(repository, CountingIds());
      cubit.generate('y1', choice);
      async.flushMicrotasks();
      cubit.follow('id-1');
      async.flushMicrotasks();
      expect(cubit.state.choice, choice);
      cubit.generate('y1', choice);
      async.flushMicrotasks();
      expect(repository.generated.map((g) => g.$2), ['id-1', 'id-2']);
      cubit.close();
    });
  });
}
