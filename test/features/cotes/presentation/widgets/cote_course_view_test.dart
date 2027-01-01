import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_bulletin_card.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_note_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_card.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_bar.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_list.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_one.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_view.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_workspace.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_labelled_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../bloc/fake_cotes_repository.dart';

/// Une classe CPL : deux étapes, chacune en deux notes /100, sans examen.
const _math = CoteCours(
  coursId: 'math',
  branche: 'Mathématiques',
  maxJournalier: 100,
  maxExamen: 0,
  maxEvalSousPeriode: 100,
);
const _fr = CoteCours(
  coursId: 'fr',
  branche: 'Français',
  maxJournalier: 100,
  maxExamen: 0,
  maxEvalSousPeriode: 100,
);

const _cpl = CoteClasse(
  classroomId: 'c1',
  decoupage: Decoupage.semestre,
  periodes: [
    CotePeriode(
      id: 'S1',
      ordre: 1,
      libelle: 'Semestre 1',
      courant: true,
      locked: false,
      examen: ColonneExamen.absente(),
      sousPeriodes: [
        CoteSousPeriode(
          id: 'P1',
          ordre: 1,
          locked: false,
          evaluation: CoteEvalEtape(id: 'E1', locked: false),
        ),
        CoteSousPeriode(
          id: 'P2',
          ordre: 2,
          locked: false,
          evaluation: CoteEvalEtape(id: 'E2', locked: false),
        ),
      ],
    ),
  ],
  rubriques: [
    CoteRubrique(id: 'r', cours: [_math, _fr]),
  ],
  eleves: [
    CoteEleve(studentId: 'e1', lastName: 'Mbaya', firstName: 'Emmanuel'),
    CoteEleve(studentId: 'e2', lastName: 'Tshala', firstName: 'Sarah'),
  ],
);

CoteCell _cell(String student, String col, double value) => CoteCell(
  key: CoteCellKey(
    studentId: student,
    coursId: 'math',
    colonneId: col,
    nature: col.startsWith('E') ? CoteNature.evalEtape : CoteNature.sousPeriode,
  ),
  serverCote: value,
);

Future<CoteSaisieBloc> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  List<CoteCell> cells = const [],
  CoteCourseSelection? selection,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeCotesRepository(classe: _cpl, cells: cells);
  final bloc = CoteSaisieBloc(repository);
  final save = CoteSaveCubit(repository);
  bloc.add(const CoteSaisieOpened('c1'));
  await tester.runAsync(
    () => bloc.stream.firstWhere((s) => s is CoteSaisieReady),
  );
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        BlocProvider.value(value: save),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: CoteWorkspace(classroomName: 'CPL', selection: selection),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  addTearDown(() async {
    await tester.runAsync(() async {
      await save.close();
      await bloc.close();
    });
  });
  return bloc;
}

const _formats = {
  'téléphone': Size(360, 740),
  '7 pouces portrait': Size(600, 960),
  '7 pouces paysage': Size(960, 600),
  '10 pouces portrait': Size(800, 1280),
  '10 pouces paysage': Size(1280, 800),
  'poste 1440': Size(1440, 900),
  'poste 1920': Size(1920, 1080),
};

void main() {
  group('unités', () {
    test('une étape réunit TE, EÉ et sa moyenne calculée', () {
      final units = CoteCourseUnit.of(yearColumns(_cpl));

      expect(units.map((u) => u.id), ['P1', 'P2']);
      expect(units.first.inputs.map((c) => c.id), ['P1', 'E1']);
      expect(units.first.result?.id, 'ETP:P1');
    });

    test('une note seule rend la ligne partielle, sa moyenne compte 0', () {
      final unit = CoteCourseUnit.of(yearColumns(_cpl)).first;
      final summary = CoteCourseSummary.of(
        eleves: _cpl.eleves,
        cours: _math,
        unit: unit,
        cells: CoteCellTable.of([
          _cell('e1', 'P1', 80),
          _cell('e1', 'E1', 60),
          _cell('e2', 'P1', 40),
        ]),
      );

      expect(summary.rows['e1']!.status, CoteRowStatus.complete);
      expect(summary.rows['e1']!.centis, 7000);
      expect(summary.rows['e2']!.status, CoteRowStatus.partial);
      expect(summary.rows['e2']!.centis, 2000);
      expect(summary.complete, 1);
      expect(summary.below, 1);
      expect(summary.bestCentis, 7000);
    });
  });

  test('le % saisi compte les cases : une étape à deux notes en attend 2', () {
    final unit = CoteCourseUnit.of(yearColumns(_cpl)).first;
    CoteCourseProgress progress(List<CoteCell> cells) =>
        CoteCourseProgress.ofUnit(
          eleves: _cpl.eleves,
          cours: const [_math],
          unit: unit,
          cells: CoteCellTable.of(cells),
        );
    final expected = _cpl.eleves.length * 2;

    expect(progress([_cell('e1', 'P1', 80)]).filled, 1);
    expect(progress(const []).expected, expected);
    expect(progress([_cell('e1', 'P1', 80), _cell('e1', 'E1', 60)]).filled, 2);
  });

  test('100 % veut dire complet, 0 % veut dire rien', () {
    // Les vecteurs du serveur, copiés tels quels : la fiche PDF et le tableau
    // de bord comptent pareil.
    final vectors =
        jsonDecode(
              File(
                'test/fixtures/academics/grade-entry-progress-vectors.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final cases = (vectors['cases'] as List).cast<Map<String, dynamic>>();
    expect(cases, hasLength(7));
    for (final c in cases) {
      expect(
        CoteCourseProgress(c['filled'] as int, c['expected'] as int).percent,
        c['percent'],
        reason: '$c',
      );
    }
  });

  for (final entry in _formats.entries) {
    testWidgets('${entry.key} : la fiche tient sans débordement', (
      tester,
    ) async {
      await _pump(tester, size: entry.value);

      expect(tester.takeException(), isNull);
      expect(find.byType(CoteCourseView), findsOneWidget);
      expect(find.textContaining('MBAYA'), findsWidgets);
    });
  }

  testWidgets('texte ×1,3 sur téléphone : aucun débordement', (tester) async {
    await _pump(tester, size: const Size(360, 740), textScale: 1.3);

    expect(tester.takeException(), isNull);
  });

  testWidgets('sous 700 : les cours en rangée, un élève à la fois, ou toute '
      'la liste', (tester) async {
    await _pump(tester, size: const Size(600, 960));

    expect(find.byType(CoteCourseList), findsNothing);
    expect(find.byType(CoteCourseStrip), findsOneWidget);
    expect(find.byType(CoteCourseOne), findsOneWidget);
    expect(find.textContaining('TSHALA'), findsNothing);

    await tester.tap(find.text('Toute la liste'));
    await tester.pump();

    expect(find.byType(CoteCourseCard), findsNWidgets(2));
  });

  testWidgets('au-delà de 700 : la liste des cours, la barre et la grille', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1024, 768));

    expect(find.byType(CoteCourseList), findsOneWidget);
    expect(find.byType(CoteCourseBar), findsWidgets);
    expect(find.byType(CoteCourseRowView), findsNWidgets(2));
  });

  testWidgets('deux notes par étape : la grille tient sans défiler de côté', (
    tester,
  ) async {
    // 1112 : la largeur de contenu d'un poste 1440, menu ouvert.
    await _pump(tester, size: const Size(1112, 900));

    final scroll = tester.widget<EteeloMinWidthScroll>(
      find.byType(EteeloMinWidthScroll),
    );
    final room = tester.getSize(find.byType(EteeloMinWidthScroll)).width;
    expect(scroll.minWidth, lessThanOrEqualTo(room));
  });

  testWidgets('hors tableau, chaque case d’une étape à deux notes se nomme', (
    tester,
  ) async {
    await _pump(tester, size: const Size(600, 960));
    expect(find.byType(CoteLabelledInput), findsNWidgets(2));
    expect(find.text('Évaluation d\'étape'), findsOneWidget);

    await tester.tap(find.text('Toute la liste'));
    await tester.pump();
    expect(find.text('Évaluation d\'étape'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la rangée des cours reste dans son cadre', (tester) async {
    await _pump(tester, size: const Size(600, 960));

    final strip = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(CoteCourseStrip),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(strip.clipBehavior, isNot(Clip.none));
  });

  testWidgets('un élève à la fois : Entrée montre le suivant et y met le '
      'curseur', (tester) async {
    await _pump(tester, size: const Size(360, 740));
    final field = find.byType(TextField).first;
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('TSHALA'), findsOneWidget);
    final next = tester.widget<TextField>(find.byType(TextField).first);
    expect(next.focusNode!.hasFocus, isTrue);
  });

  testWidgets('les cases de saisie font au moins 48 dp', (tester) async {
    await _pump(tester, size: const Size(1280, 800));

    final cell = tester.getSize(find.byType(CoteNoteCell).first);
    expect(cell.height, greaterThanOrEqualTo(48));
  });

  testWidgets('Entrée descend à l\'élève suivant, même colonne', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));

    // Deux élèves × (TE, EÉ) : Mbaya TE, Mbaya EÉ, Tshala TE, Tshala EÉ.
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, '75');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final focused = tester.widget<TextField>(find.byType(TextField).at(2));
    expect(focused.focusNode!.hasFocus, isTrue);
  });

  testWidgets('la moyenne de l\'étape suit la frappe', (tester) async {
    final bloc = await _pump(
      tester,
      size: const Size(1440, 900),
      cells: [_cell('e1', 'E1', 60)],
    );

    await tester.enterText(find.byType(TextField).first, '80');
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(find.text('70'), findsWidgets);
    expect(bloc.state, isA<CoteSaisieReady>());
  });

  testWidgets('le mode Par élève ouvre le bulletin d\'un élève', (
    tester,
  ) async {
    final selection = CoteCourseSelection();
    addTearDown(selection.dispose);
    await _pump(tester, size: const Size(1440, 900), selection: selection);

    // La bascule vit dans le bandeau ; l'espace de travail suit la sélection.
    selection.view = CoteSaisieView.eleve;
    await tester.pump();

    expect(find.byType(CoteCourseView), findsNothing);
    expect(find.byType(CoteBulletinCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choisir une branche change la fiche', (tester) async {
    final selection = CoteCourseSelection();
    addTearDown(selection.dispose);
    await _pump(tester, size: const Size(1440, 900), selection: selection);

    await tester.tap(
      find.descendant(
        of: find.byType(CoteCourseList),
        matching: find.text('Français'),
      ),
    );
    await tester.pump();

    expect(selection.coursId, 'fr');
    expect(
      find.descendant(
        of: find.byType(CoteCourseBar),
        matching: find.text('Français'),
      ),
      findsWidgets,
    );
  });
}
