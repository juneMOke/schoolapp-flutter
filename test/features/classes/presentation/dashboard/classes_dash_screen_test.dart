import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chart_bar.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_cycle_row.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_table_cells.dart';

import 'class_dash_harness.dart';
import 'class_dash_samples.dart';
import 'classes_dash_cubit_test.dart' show FakeYears;

const _empty = ClassesBoard(academicYearId: 'ay-1', cycles: []);

void main() {
  setUpAll(() => registerFallbackValue(const AuthLogoutRequested()));

  Finder bar(String name) => find.byWidgetPredicate(
    (w) => w is ClassDashChartBar && w.row.classroom.name == name,
  );
  List<String> tableNames(WidgetTester tester) => [
    for (final cell in tester.widgetList<ClassDashNameCell>(
      find.byType(ClassDashNameCell),
    ))
      cell.row.classroom.name,
  ];

  group('chiffres', () {
    testWidgets('tuiles, résumé et total disent la même chose (TB1)', (
      tester,
    ) async {
      await ClassDashBench().pump(tester);
      expect(
        find.text('21 classes · 4 cycles · 15 élèves par classe en moyenne'),
        findsOneWidget,
      );
      expect(find.text('324'), findsOneWidget);
      expect(find.text('56 % des actifs'), findsOneWidget);
      expect(find.text('44 % des actifs'), findsOneWidget);
      expect(find.text('dans 4 cycles'), findsOneWidget);
      expect(find.text('Total · 21 classes'), findsOneWidget);
      expect(find.text('324 élèves'), findsOneWidget);
      expect(find.text('6 classes · 43 % des élèves'), findsOneWidget);
      expect(find.text('moyenne 23,0'), findsOneWidget);
      expect(find.text('1–10 sur 21 classes'), findsOneWidget);
    });

    testWidgets('« vs l\'an dernier » : plus, moins, stable, rien (TB3)', (
      tester,
    ) async {
      for (final (before, text) in [
        (297, '+27 vs l’an dernier'),
        (330, '−6 vs l’an dernier'),
        (324, 'stable vs l’an dernier'),
      ]) {
        await ClassDashBench(years: FakeYears(students: before)).pump(tester);
        expect(find.text(text), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
      await ClassDashBench(years: FakeYears(students: null)).pump(tester);
      expect(find.textContaining('l’an dernier'), findsNothing);
    });

    testWidgets('« À jour » suit la dernière synchronisation (TB12)', (
      tester,
    ) async {
      Future<void> at(Duration? age) => ClassDashBench().pump(
        tester,
        sync: SyncStatusState(
          status: SyncStatus.synced,
          lastSyncAtMs: age == null
              ? null
              : kNow.subtract(age).millisecondsSinceEpoch,
        ),
      );
      for (final (age, text) in [
        (const Duration(minutes: 3), 'À jour · il y a 3 min'),
        (const Duration(minutes: -2), 'À jour · à l’instant'),
        (const Duration(hours: 5), 'À jour · il y a 5 h'),
        (const Duration(days: 2), 'Dernière synchronisation · il y a 2 jours'),
      ]) {
        await at(age);
        expect(find.text(text), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
      await at(null);
      expect(find.textContaining('À jour'), findsNothing);
    });
  });

  group('blocs', () {
    testWidgets('un cycle déplié referme l\'autre ; ses liens règlent '
        'graphique et tableau (TB4)', (tester) async {
      final bench = ClassDashBench();
      await bench.pump(tester);
      Finder row(String key) => find.byWidgetPredicate(
        (w) => w is ClassDashCycleRow && w.cycle.key == key,
      );
      bool open(String key) => tester.widget<ClassDashCycleRow>(row(key)).open;
      Finder name(String key, String text) =>
          find.descendant(of: row(key), matching: find.text(text));

      await tester.tap(name('primaire', 'Primaire'));
      await tester.pumpAndSettle();
      await tester.tap(name('cteb', 'CTEB'));
      await tester.pumpAndSettle();
      expect((open('primaire'), open('cteb')), (false, true));

      await tester.tap(find.text('Voir le graphique des niveaux'));
      await tester.pumpAndSettle();
      expect(bar('7ème CTEB A'), findsOneWidget);
      expect(find.text('moyenne 28,5'), findsOneWidget);

      await tester.ensureVisible(find.text('Filtrer le tableau sur ce cycle'));
      await tester.tap(find.text('Filtrer le tableau sur ce cycle'));
      await tester.pumpAndSettle();
      expect(tableNames(tester), ['7ème CTEB A', '8ème CTEB A']);
      expect(
        find.text('2 classes · CTEB · triez en touchant une colonne'),
        findsOneWidget,
      );
      expect(bench.address, contains('cycle=cteb'));
      expect(bench.address, contains('filtre=cteb'));
      expect(bench.address, contains('niveaux=cteb'));
    });

    testWidgets('le graphique choisit son cycle, la barre ouvre sa classe '
        '(TB5)', (tester) async {
      await ClassDashBench().pump(tester);
      await tester.tap(find.text('Humanités').at(1));
      await tester.pumpAndSettle();
      expect(find.byType(ClassDashChartBar), findsNWidgets(10));
      expect(find.text('1ère Sci'), findsOneWidget);
      // Le tableau, lui, n'a pas bougé.
      expect(find.text('Total · 21 classes'), findsOneWidget);
      await tester.tap(bar('1ère pédagogique A'));
      await tester.pumpAndSettle();
      expect(find.text('1ÈRE PÉDAGOGIQUE'), findsOneWidget);
    });

    testWidgets('la barre tenue dit ses nombres', (tester) async {
      await ClassDashBench().pump(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(bar('3ème primaire A')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('12 F · 13 G · 48 % filles'), findsOneWidget);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(find.text('12 F · 13 G · 48 % filles'), findsNothing);
    });

    testWidgets('tri dans les deux sens, recherche, pages (TB6)', (
      tester,
    ) async {
      await ClassDashBench().pump(tester);
      expect(tableNames(tester), hasLength(10));
      expect(tableNames(tester).first, '7ème CTEB A');
      Finder header(String label) => find.descendant(
        of: find.byType(ClassDashSortHeader),
        matching: find.text(label),
      );
      await tester.tap(header('EFFECTIF'));
      await tester.pumpAndSettle();
      expect(tableNames(tester).first, '4ème scientifique A');
      await tester.tap(header('CLASSE'));
      await tester.pumpAndSettle();
      expect(tableNames(tester).first, '1ère commerciale A');
      await tester.enterText(find.byType(TextField).first, 'NGALULA');
      await tester.pumpAndSettle();
      expect(tableNames(tester), ['5ème primaire A']);
      expect(find.text('Total · 1 classe'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      expect(
        find.text('Aucune classe ne correspond à la recherche.'),
        findsOneWidget,
      );
    });

    testWidgets('l\'adresse rouvre cycle, filtre et tri (TB14)', (
      tester,
    ) async {
      await ClassDashBench().pump(
        tester,
        location: '/home/classes-dashboard?filtre=cteb&tri=load-asc&cycle=cteb',
      );
      expect(tableNames(tester), ['8ème CTEB A', '7ème CTEB A']);
      expect(find.text('Voir le graphique des niveaux'), findsOneWidget);
    });
  });

  group('année passée (TB10, TB11)', () {
    Future<void> choose(WidgetTester tester) async {
      await tester.tap(find.text('2026-2027 (en cours)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2025-2026').last);
      await tester.pumpAndSettle();
    }

    PastYearBoard past({bool fresh = true}) => PastYearBoard(
      board: sampleBoard(year: 'ay-0'),
      fetchedAt: DateTime(2026, 12, 20),
      isFresh: fresh,
    );

    testWidgets('clôturée, sans « À jour » ni liens', (tester) async {
      final bench = ClassDashBench(boards: FakeBoards(past: Right(past())));
      await bench.pump(tester);
      await choose(tester);
      expect(find.text('année clôturée'), findsOneWidget);
      expect(find.textContaining('À jour'), findsNothing);
      expect(bench.address, contains('annee=ay-0'));
      await tester.tap(bar('1ère primaire A'));
      await tester.pumpAndSettle();
      expect(find.text('Répartition des élèves'), findsNothing);
    });

    testWidgets('hors ligne, la copie dit sa date', (tester) async {
      await ClassDashBench(
        boards: FakeBoards(past: Right(past(fresh: false))),
      ).pump(tester);
      await choose(tester);
      expect(find.text('Copie du 20 déc. 2026'), findsOneWidget);
    });

    testWidgets('jamais ouverte et hors ligne : pas de connexion', (
      tester,
    ) async {
      await ClassDashBench().pump(tester);
      await choose(tester);
      expect(find.text('Pas de connexion'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });

  group('états (TB15)', () {
    testWidgets('refus : jamais de réessai, aucune lecture', (tester) async {
      final bench = ClassDashBench();
      await bench.pump(tester, permissions: const ['classroom.read']);
      expect(find.text('Accès refusé'), findsOneWidget);
      expect(find.text('Contacter l’administrateur'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
      verifyNever(() => bench.offline.add(const ClassroomsSyncRequested()));
    });

    testWidgets('session expirée : se reconnecter', (tester) async {
      final bench = ClassDashBench(
        boards: FakeBoards(current: const Left(UnauthorizedFailure())),
      );
      await bench.pump(
        tester,
        yearContext: const AcademicYearContextState(
          status: AcademicYearContextLoadStatus.failure,
          sessionExpired: true,
        ),
      );
      expect(find.text('Session expirée'), findsOneWidget);
      await tester.tap(find.text('Se reconnecter'));
      verify(() => bench.auth.add(const AuthLogoutRequested())).called(1);
    });

    testWidgets('erreur, puis réessai réussi', (tester) async {
      final bench = ClassDashBench(
        boards: FakeBoards(current: const Left(StorageFailure())),
      );
      await bench.pump(tester);
      expect(find.text('Erreur du serveur'), findsOneWidget);
      bench.boards.current = Right(sampleBoard());
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('324'), findsOneWidget);
    });

    testWidgets('chargement', (tester) async {
      await ClassDashBench().pump(
        tester,
        yearContext: const AcademicYearContextState.initial(),
        settle: false,
      );
      await tester.pump();
      expect(
        find.bySemanticsLabel('Chargement du tableau de bord des classes'),
        findsOneWidget,
      );
    });

    testWidgets('école sans classe, tablette jamais synchronisée', (
      tester,
    ) async {
      FakeBoards none() => FakeBoards(current: const Right(_empty));
      await ClassDashBench(boards: none()).pump(tester);
      expect(find.text('Aucune classe pour cette année'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await ClassDashBench(
        boards: none(),
      ).pump(tester, sync: const SyncStatusState(status: SyncStatus.offline));
      expect(find.text('Pas de connexion'), findsOneWidget);
    });

    testWidgets('un seul tirage des classes par montage', (tester) async {
      final bench = ClassDashBench();
      await bench.pump(tester);
      verify(
        () => bench.offline.add(const ClassroomsSyncRequested()),
      ).called(1);
      verify(
        () => bench.year.add(const AcademicYearContextRequested()),
      ).called(1);
    });
  });
}
