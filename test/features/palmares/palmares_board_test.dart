import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_codes.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_board.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

PalmaresBranche _b(String id, String name, {double max = 100}) =>
    PalmaresBranche(ligneId: id, libelle: name, libelleCourt: name, max: max);

final _fr = _b('fr', 'Français');
final _math = _b('ma', 'Mathématiques');

PalmaresEleve _e(
  String id,
  String nom, {
  required double? fr,
  required double? math,
  int? place,
  bool nonClasse = false,
  ClassroomMemberGender genre = ClassroomMemberGender.female,
}) {
  final total = (fr ?? 0) + (math ?? 0);
  return PalmaresEleve(
    studentId: id,
    nom: nom,
    prenom: 'P',
    genre: genre,
    totaux: {'fr': fr, 'ma': math},
    total: nonClasse ? null : total,
    pourcentage: nonClasse ? null : total / 2,
    place: place,
    nonClasse: nonClasse,
  );
}

Palmares _palmares() => Palmares(
  entete: const PalmaresEntete(
    classe: 'Grade 10',
    anneeScolaire: '2026-2027',
    porteeLibelle: 'Étape 1',
    effectif: 4,
    classes: 3,
  ),
  parties: [
    PalmaresPartie(id: 'p', libelle: '', branches: [_fr, _math]),
  ],
  maxTotal: 200,
  eleves: [
    _e('a', 'ALPHA', fr: 90, math: 30, place: 1),
    _e(
      'b',
      'BETA',
      fr: 40,
      math: 70,
      place: 2,
      genre: ClassroomMemberGender.male,
    ),
    _e('c', 'GAMMA', fr: 20, math: 40, place: 3),
    _e(
      'd',
      'DELTA',
      fr: 80,
      math: null,
      nonClasse: true,
      genre: ClassroomMemberGender.male,
    ),
  ],
);

void main() {
  group('PalmaresCodes', () {
    test('abrège en trois lettres, sans jamais deux fois le même', () {
      final codes = PalmaresCodes.of([
        _b('1', 'Français'),
        _b('2', 'Physique'),
        _b('3', 'Philosophie'),
        _b('4', 'Éducation physique'),
        _b('5', 'Éducation civique et morale'),
        _b('6', 'TIC'),
      ]);
      expect(codes['1'], 'FRA');
      expect(codes['2'], 'PHY');
      expect(codes['3'], 'PHI');
      expect(codes['4'], 'ÉDU');
      expect(codes['5'], isNot('ÉDU'));
      expect(codes['6'], 'TIC');
      expect(codes.values.toSet(), hasLength(6));
    });
  });

  group('PalmaresStats', () {
    test('ne compte que les classés, branche par branche', () {
      final stats = PalmaresStats.of(_palmares());
      expect(stats.ranked.map((e) => e.nom), ['ALPHA', 'BETA', 'GAMMA']);
      expect(stats.notRanked, 1);
      expect(stats.average, closeTo((60 + 55 + 30) / 3, 1e-9));
      expect(stats.passed, 2);
      expect(stats.girls, 2);
      expect(stats.boys, 2);
      expect(stats.bins, [0, 1, 1, 1, 0]);
      final fr = stats.branches.first;
      expect(fr.average, closeTo(50, 1e-9));
      expect(fr.best, 90);
      expect(fr.passed, 1);
      expect(stats.byStrength.first.branche.ligneId, 'fr');
      expect(stats.weakBranches, 1);
    });
  });

  testWidgets('toucher une branche classe la grille par elle', (tester) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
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
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(1440, 2400),
                disableAnimations: true,
              ),
              child: PalmaresBoard(palmares: _palmares()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double top(String nom) => tester.getTopLeft(find.text(nom).last).dy;
    expect(top('ALPHA'), lessThan(top('BETA')));

    await tester.tap(find.bySemanticsLabel('Classer par Mathématiques'));
    await tester.pumpAndSettle();
    expect(top('BETA'), lessThan(top('ALPHA')));
    expect(
      find.text(
        'Classé par Mathématiques. Touchez-la encore pour revenir au '
        'palmarès.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Classer par Mathématiques'));
    await tester.pumpAndSettle();
    expect(top('ALPHA'), lessThan(top('BETA')));
  });
}
