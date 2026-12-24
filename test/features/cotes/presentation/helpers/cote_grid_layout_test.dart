import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';

CoteCours _cours(String id) =>
    CoteCours(coursId: id, branche: id, maxJournalier: 10, maxExamen: 20);

CoteColumn _column(String id, CoteColumnKind kind, {String periodeId = 'S1'}) =>
    CoteColumn(
      id: id,
      kind: kind,
      periodeId: periodeId,
      numero: 1,
      locked: false,
      sousPeriodeCount: 2,
    );

/// La suite des lignes : `D`/`B` une bande qui porte sa somme, `d`/`b` une
/// bande sans somme, `c` un cours, `.` la fin d'une rubrique.
String _shape(List<CoteGridRow> rows) => rows
    .map(
      (row) => switch (row) {
        CoteRubriqueRow(:final isDomain, showsSum: true) =>
          isDomain ? 'D' : 'B',
        CoteRubriqueRow(:final isDomain) => isDomain ? 'd' : 'b',
        CoteCourseRow(:final last) => last ? 'c.' : 'c',
      },
    )
    .join();

void main() {
  group('coteGridRows', () {
    test('la somme est dans la bande ; la dernière ligne ferme', () {
      final rows = coteGridRows([
        CoteRubrique(
          id: 'd',
          label: 'Domaine',
          sousRubriques: [
            CoteRubrique(
              id: 'b',
              label: 'Français',
              cours: [_cours('a'), _cours('b')],
            ),
          ],
        ),
      ]);
      expect(_shape(rows), 'DBcc.');
    });

    test('un domaine d\'un seul cours garde sa somme', () {
      final rows = coteGridRows([
        CoteRubrique(id: 'd', label: 'Sciences', cours: [_cours('a')]),
      ]);
      expect(_shape(rows), 'Dc.');
    });

    test('une branche d\'un seul cours ne répète pas sa ligne', () {
      final rows = coteGridRows([
        CoteRubrique(
          id: 'd',
          label: 'Sciences',
          sousRubriques: [
            CoteRubrique(
              id: 'b1',
              label: 'Maths',
              cours: [_cours('a'), _cours('b')],
            ),
            CoteRubrique(id: 'b2', label: 'Techno', cours: [_cours('c')]),
          ],
        ),
      ]);
      expect(_shape(rows), 'DBcc.bc.');
    });

    test('une grille plate reste sans bande', () {
      final rows = coteGridRows([
        CoteRubrique(id: 'n', cours: [_cours('a'), _cours('b')]),
      ]);
      expect(_shape(rows), 'cc.');
    });
  });

  group('pliage', () {
    final rubriques = [
      CoteRubrique(
        id: 'd',
        label: 'Domaine',
        sousRubriques: [
          CoteRubrique(
            id: 'b',
            label: 'Branche',
            cours: [_cours('a'), _cours('b')],
          ),
          CoteRubrique(id: 'c', label: 'Seule', cours: [_cours('c')]),
        ],
      ),
    ];

    test('une branche repliée garde son titre et sa somme', () {
      final rows = coteGridRows(rubriques, collapsed: {'b'});
      expect(_shape(rows), 'DBbc.');
      expect((rows[1] as CoteRubriqueRow).collapsed, isTrue);
    });

    test('un domaine replié cache ses branches, somme gardée', () {
      expect(_shape(coteGridRows(rubriques, collapsed: {'d'})), 'D');
    });

    test('une branche d\'un seul cours, repliée, montre sa somme', () {
      expect(_shape(coteGridRows(rubriques, collapsed: {'c'})), 'DBcc.B');
    });
  });

  group('la note : rouge soulignée sous la moitié, verte dès la moitié', () {
    test('le seuil se juge sur les points', () {
      expect(coteScoreInk(999, 2000), AppColors.error);
      expect(coteScoreMark(999, 2000), TextDecoration.underline);
      expect(coteScoreInk(1000, 2000), AppColors.vertSavane);
      expect(coteScoreMark(1000, 2000), isNull);
    });

    test('sans note ni maximum, rien à juger', () {
      expect(coteScoreInk(null, 2000), isNull);
      expect(coteScoreMark(null, 2000), isNull);
      expect(coteScoreInk(0, 0), isNull);
      expect(coteScoreMark(0, 0), isNull);
    });
  });

  group('cotePercentInk', () {
    test('rouge sous 50 %, bleu dès 50 %, vert dès 70 %', () {
      expect(cotePercentInk(999, 2000), AppColors.error);
      expect(cotePercentInk(1000, 2000), AppColors.bleuArdoise);
      expect(cotePercentInk(1399, 2000), AppColors.bleuArdoise);
      expect(cotePercentInk(1400, 2000), AppColors.vertSavane);
      expect(cotePercentInk(2000, 2000), AppColors.vertSavane);
    });

    test('un arrondi ne fait pas passer 49,6 % à la moitié', () {
      expect(cotePercentInk(992, 2000), AppColors.error);
    });

    test('rien de rempli : rien à juger', () {
      expect(cotePercentInk(0, 0), isNull);
    });
  });

  group('CoteGridMetrics', () {
    final columns = [
      _column('P1', CoteColumnKind.periode),
      _column('P2', CoteColumnKind.periode),
      _column('EX', CoteColumnKind.examen),
    ];

    test('la colonne des cours suit le nom le plus long, plafonnée', () {
      double course(double width, double longest) => CoteGridMetrics.of(
        width,
        columns,
        longestCourse: longest,
      ).courseWidth;
      expect(course(1900, 60), AppDimensions.coteCourseColumn);
      expect(course(1900, 900), AppDimensions.coteCourseColumnMax);
      // Sans place, elle garde son minimum.
      expect(course(600, 900), AppDimensions.coteCourseColumn);
    });

    test('au téléphone, la zone des notes disparaît et la grille tient', () {
      final metrics = CoteGridMetrics.of(326, columns);
      expect(metrics.phone, isTrue);
      expect(metrics.centerWidth, 0);
      expect(metrics.minGridWidth, lessThanOrEqualTo(326));
    });
  });
}
