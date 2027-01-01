import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../bloc/fake_cotes_repository.dart';

const _longName = 'Éducation civique et morale, vie courante et citoyenneté';

const _classe = CoteClasse(
  classroomId: 'c1',
  decoupage: Decoupage.semestre,
  periodes: [
    CotePeriode(
      id: 'S1',
      ordre: 1,
      libelle: 'Semestre 1',
      courant: true,
      locked: false,
      sousPeriodes: [
        CoteSousPeriode(id: 'P1', ordre: 1, locked: false),
        CoteSousPeriode(id: 'P2', ordre: 2, locked: false),
      ],
    ),
  ],
  rubriques: [
    CoteRubrique(
      id: 'd1',
      label: 'Domaine des langues',
      sousRubriques: [
        CoteRubrique(
          id: 'b1',
          label: 'Français',
          cours: [
            CoteCours(
              coursId: 'a',
              branche: _longName,
              maxJournalier: 10,
              maxExamen: 20,
            ),
            CoteCours(
              coursId: 'b',
              branche: 'Vocabulaire',
              maxJournalier: 20,
              maxExamen: 40,
            ),
          ],
        ),
      ],
    ),
  ],
  eleves: [CoteEleve(studentId: 's1', lastName: 'Mbaya', firstName: 'Ada')],
);

Future<CoteSaisieBloc> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = CoteSaisieBloc(
    FakeCotesRepository(
      classe: _classe,
      cells: const [
        CoteCell(
          key: CoteCellKey(
            studentId: 's1',
            coursId: 'a',
            colonneId: 'P1',
            nature: CoteNature.sousPeriode,
          ),
          serverCote: 4,
        ),
        CoteCell(
          key: CoteCellKey(
            studentId: 's1',
            coursId: 'b',
            colonneId: 'P1',
            nature: CoteNature.sousPeriode,
          ),
          serverCote: 15.5,
        ),
      ],
    ),
  );
  bloc.add(
    const CoteSaisieOpened(
      'c1',
      scope: CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
    ),
  );
  await tester.runAsync(
    () => bloc.stream.firstWhere((s) => s is CoteSaisieReady),
  );
  var collapsed = <String>{};
  await tester.pumpWidget(
    BlocProvider.value(
      value: bloc,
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
            child: StatefulBuilder(
              builder: (context, setState) => CoteGrid(
                enterMove: CoteMove.down,
                collapsed: collapsed,
                onToggleRubrique: (id) => setState(() {
                  collapsed = collapsed.contains(id)
                      ? (collapsed.toSet()..remove(id))
                      : {...collapsed, id};
                }),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  addTearDown(() => tester.runAsync(bloc.close));
  return bloc;
}

void main() {
  testWidgets('la grille suit le bulletin : bandes, barème, maxima', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('DOMAINE DES LANGUES'), findsOneWidget);
    expect(find.text('FRANÇAIS'), findsOneWidget);
    expect(find.text('Sous-total'), findsNothing);
    // Le nom et son barème, dessous.
    expect(find.text(_longName), findsOneWidget);
    expect(find.text('sur 10 · ex. 20'), findsOneWidget);
    expect(find.text('sur 20 · ex. 40'), findsOneWidget);
    // Σ des maxima : 10 + 20 par période, 20 + 40 à l'examen.
    expect(find.text('30'), findsWidgets);
    expect(find.text('60'), findsWidgets);
    // Σ de P1 : la bande du domaine, celle de la branche, le total.
    expect(find.text('19,5'), findsAtLeastNWidgets(3));
  });

  testWidgets('une note sous la moitié : rouge et soulignée, sinon verte', (
    tester,
  ) async {
    await _pump(tester);
    TextStyle? style(String value) => tester
        .widget<TextField>(
          find.ancestor(of: find.text(value), matching: find.byType(TextField)),
        )
        .style;
    // 4/10 et 15,5/20.
    expect(style('4')?.color, AppColors.error);
    expect(style('4')?.decoration, TextDecoration.underline);
    expect(style('15,5')?.color, AppColors.vertSavane);
    expect(style('15,5')?.decoration, isNot(TextDecoration.underline));
    Color? percent(String text) =>
        tester.widget<Text>(find.text(text).first).style?.color;
    expect(percent('40 %'), AppColors.error);
    expect(percent('78 %'), AppColors.vertSavane);
  });

  testWidgets('une branche se replie : il reste son titre et sa somme', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(_longName), findsOneWidget);

    await tester.tap(find.text('FRANÇAIS'));
    await tester.pump();
    expect(find.text(_longName), findsNothing);
    expect(find.text('19,5'), findsWidgets);

    await tester.tap(find.text('FRANÇAIS'));
    await tester.pump();
    expect(find.text(_longName), findsOneWidget);
  });

  testWidgets('le lecteur d\'écran replie une rubrique', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    expect(find.text(_longName), findsOneWidget);

    // excludeSemantics retirait l'action de l'InkWell : le bouton annoncé
    // était inerte.
    final node = tester.getSemantics(find.bySemanticsLabel('Français'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Français'));
    await tester.pump();
    expect(find.text(_longName), findsNothing);
    handle.dispose();
  });

  testWidgets('un domaine replié cache ses branches', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('DOMAINE DES LANGUES'));
    await tester.pump();
    expect(find.text('FRANÇAIS'), findsNothing);
    expect(find.text('19,5'), findsWidgets);
  });

  testWidgets('replier une frappe en cours l\'enregistre', (tester) async {
    final bloc = await _pump(tester);
    final field = find.byType(TextField).at(1);
    await tester.tap(field);
    await tester.pump();
    tester.testTextInput.enterText('9');
    await tester.pump();

    await tester.tap(find.text('FRANÇAIS'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    final state = bloc.state as CoteSaisieReady;
    final cell = state.cells.cell('s1', 'a', 'P2');
    expect(cell?.displayedValue, 9);
    expect(cell?.hasDraft, isTrue);
  });
}
