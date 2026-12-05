import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/data/models/cote_classe_dto.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_etape.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

/// Réponses réelles du back (sérialisation MockMvc, services réels), reçues le
/// 2026-12-05 : classe « Grade 1 », 2 semestres de 2 étapes, Français et Maths
/// avec éval d'étape. KABONGO : FR TE1 80, EE1 61, MA TE1 90 ; ILUNGA : FR TE1
/// 50 ; ZOLA : rien.
const _sp1 = '7c1e0c4a-0000-4000-8000-0000000000c1';
const _ee1 = '147a490f-4fdf-57cd-9505-ac7c5d710919';
const _fr = '7c1e0c4a-0000-4000-8000-0000000000e1';
const _ma = '7c1e0c4a-0000-4000-8000-0000000000e2';
const _kabongo = '7c1e0c4a-0000-4000-8000-0000000000f1';

Map<String, dynamic> _cellule(
  String cours,
  double cote, {
  String? sp,
  String? ee,
}) => {
  'studentId': _kabongo,
  'coursId': cours,
  'sousPeriodeId': sp,
  'periodeScolaireId': null,
  'evalSousPeriodeId': ee,
  'cote': cote,
  'calculee': null,
  'updatedAt': '2026-12-05T09:00:00Z',
};

final _structure = <String, dynamic>{
  'classroomId': 'c',
  'periodType': 'SEMESTER',
  'periodes': [
    {
      'id': 'b1',
      'ordre': 1,
      'libelle': 'Semestre 1',
      'courant': true,
      'locked': false,
      'sousPeriodes': [
        {
          'id': _sp1,
          'ordre': 1,
          'locked': false,
          'libelle': 'Étape 1',
          'libelleCourt': 'É1',
          'evaluation': {
            'id': _ee1,
            'libelle': 'Éval. étape 1',
            'libelleCourt': 'EÉ1',
            'locked': false,
          },
        },
      ],
      'examen': null,
    },
  ],
  'rubriques': [
    {
      'id': 'r',
      'cours': [
        {
          'coursId': _fr,
          'branche': 'Français',
          'maxJournalier': 100,
          'maxExamen': 0,
          'maxEvalSousPeriode': 100,
        },
        {
          'coursId': _ma,
          'branche': 'Mathématiques',
          'maxJournalier': 100,
          'maxExamen': 0,
          'maxEvalSousPeriode': 100,
        },
      ],
    },
  ],
  'eleves': <Object?>[],
};

final _palmares = <String, dynamic>{
  'entete': {
    'classroomId': '01',
    'classe': 'Grade 1',
    'titulaire': null,
    'anneeScolaire': '2026-2027',
    'portee': 'SOUS_PERIODE',
    'porteeId': _sp1,
    'porteeLibelle': 'Étape 1',
    'effectif': 3,
    'classes': 2,
  },
  'parties': [
    {
      'id': '11',
      'libelle': 'Langues',
      'branches': [
        {
          'ligneId': 'd1',
          'libelle': 'Français',
          'libelleCourt': 'Français',
          'max': 100.00,
        },
      ],
    },
    {
      'id': '12',
      'libelle': 'Sciences',
      'branches': [
        {
          'ligneId': 'd2',
          'libelle': 'Mathématiques',
          'libelleCourt': 'Mathématiques',
          'max': 100.00,
        },
      ],
    },
  ],
  'maxTotal': 200.00,
  'eleves': [
    {
      'studentId': 'f1',
      'nom': 'KABONGO',
      'postnom': 'MWAMBA',
      'prenom': 'Grâce',
      'genre': 'FEMALE',
      'totaux': [
        {'ligneId': 'd1', 'total': 70.50},
        {'ligneId': 'd2', 'total': 45.00},
      ],
      'total': 115.50,
      'pourcentage': 57.75,
      'place': 1,
      'exAequo': false,
      'nonClasse': false,
    },
    {
      'studentId': 'f2',
      'nom': 'ILUNGA',
      'postnom': null,
      'prenom': 'Daniel',
      'genre': 'MALE',
      'totaux': [
        {'ligneId': 'd1', 'total': 25.00},
        {'ligneId': 'd2', 'total': null},
      ],
      'total': 25.00,
      'pourcentage': 12.50,
      'place': 2,
      'exAequo': false,
      'nonClasse': false,
    },
    {
      'studentId': 'f3',
      'nom': 'ZOLA',
      'postnom': null,
      'prenom': null,
      'genre': 'MALE',
      'totaux': [
        {'ligneId': 'd1', 'total': null},
        {'ligneId': 'd2', 'total': null},
      ],
      'total': null,
      'pourcentage': null,
      'place': null,
      'exAequo': false,
      'nonClasse': true,
    },
  ],
};

void main() {
  final l10n = AppLocalizationsFr();

  test('/resultats/periodes : les étapes, par sousPeriodeId', () {
    final periode = PeriodeScolaireModel.fromJson(const {
      'periodeScolaireId': 'b1',
      'ordre': 1,
      'periodType': 'SEMESTER',
      'libelle': 'Semestre 1',
      'startDate': '2026-09-01',
      'endDate': '2027-01-30',
      'statut': 'OUVERTE',
      'courant': true,
      'sousPeriodes': [
        {
          'sousPeriodeId': 'c1',
          'ordre': 1,
          'libelle': 'Étape 1',
          'libelleCourt': 'É1',
          'statut': 'OUVERTE',
        },
        {
          'sousPeriodeId': 'c2',
          'ordre': 2,
          'libelle': 'Étape 2',
          'libelleCourt': 'É2',
          'statut': 'OUVERTE',
        },
      ],
    }).toEntity();
    expect(periode.sousPeriodes.map((s) => s.id), ['c1', 'c2']);
    expect(periode.sousPeriodes.first.intitule?.libelleCourt, 'É1');
  });

  test('/cotes : colonnes, titres et étapes recalculées comme le serveur', () {
    final classe = coteClasseFromStructure(_structure);
    final columns = yearColumns(classe);
    expect(
      columns.map((c) => CoteLabels.columnShort(l10n, classe.decoupage, c)),
      ['TE1', 'EÉ1', 'É1 :2', 'Tot. S1'],
    );

    final cells = [
      for (final raw in [
        _cellule(_fr, 80, sp: _sp1),
        _cellule(_fr, 61, ee: _ee1),
        _cellule(_ma, 90, sp: _sp1),
      ])
        CoteCelluleDto.tryParse(raw)!,
    ];
    expect(cells[1].nature, CoteNature.evalEtape);
    expect(cells[1].colonneId, _ee1);

    final table = CoteCellTable.of([
      for (final c in cells)
        CoteCell(
          key: CoteCellKey(
            studentId: c.studentId,
            coursId: c.coursId,
            colonneId: c.colonneId,
            nature: c.nature,
          ),
          serverCote: c.cote,
        ),
    ]);
    final etape = columns.firstWhere((c) => c.kind == CoteColumnKind.etape);
    const calculator = CoteCalculator();
    CoteEtape? of(String cours) => calculator.etape(
      studentId: _kabongo,
      course: classe.allCours.firstWhere((c) => c.coursId == cours),
      column: etape,
      cells: table,
    );
    expect(of(_fr), const CoteEtape(7050));
    expect(of(_ma), const CoteEtape(4500, partielle: true));
  });

  test('/palmares : lu tel quel, affiché à deux décimales', () {
    final palmares = PalmaresWire.parse(_palmares);
    expect(palmares.entete.titulaire, isNull);
    expect(palmares.maxTotal, 200);
    final [kabongo, ilunga, zola] = palmares.eleves;
    expect(kabongo.totaux['d1'], 70.5);
    expect(PalmaresFormat.percent(kabongo.pourcentage!), '57,75');
    expect(ilunga.totaux['d2'], isNull);
    expect(PalmaresFormat.score(ilunga.totaux['d2']), isNot('0'));
    expect(zola.nonClasse, isTrue);
    expect(zola.place, isNull);
    expect(palmares.branches.map((b) => b.libelleCourt), [
      'Français',
      'Mathématiques',
    ]);
  });
}
