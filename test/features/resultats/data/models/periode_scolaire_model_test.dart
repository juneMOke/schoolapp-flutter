import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

void main() {
  group('PeriodeScolaireModel (parseur tolérant)', () {
    test('uniteBulletin : ETAPE se lit, absent vaut par période', () {
      PeriodeScolaire parse(Map<String, dynamic> json) =>
          PeriodeScolaireModel.fromJson({'id': 'p', ...json}).toEntity();

      expect(parse({'uniteBulletin': 'ETAPE'}).unite, UniteBulletin.etape);
      expect(parse({'uniteBulletin': 'PERIODE'}).unite, UniteBulletin.periode);
      expect(parse({}).unite, UniteBulletin.periode);
    });

    test('contrat réel PeriodeScolaireResumeDto → entité complète', () {
      final entity = PeriodeScolaireModel.fromJson(const {
        'periodeScolaireId': 'ps-2',
        'ordre': 2,
        'periodType': 'SEMESTER',
        'libelle': 'Semestre 2',
        'startDate': '2026-02-01',
        'endDate': '2026-07-15',
        'statut': 'OUVERTE',
        'courant': true,
      }).toEntity();

      expect(entity.id, 'ps-2');
      expect(entity.ordre, 2);
      expect(entity.decoupage, Decoupage.semestre);
      expect(entity.statut, StatutPeriode.ouverte);
      expect(entity.libelle, 'Semestre 2');
      expect(entity.startDate, DateTime(2026, 2, 1));
      expect(entity.endDate, DateTime(2026, 7, 15));
      expect(entity.courant, isTrue);
    });

    test('clés canoniques → entité mappée (découpage + statut + libellé)', () {
      final model = PeriodeScolaireModel.fromJson(const {
        'id': 'p1',
        'ordre': 1,
        'periodType': 'TRIMESTRE',
        'statut': 'OUVERTE',
        'libelle': '1er trimestre',
      });
      final entity = model.toEntity();

      expect(entity.id, 'p1');
      expect(entity.ordre, 1);
      expect(entity.decoupage, Decoupage.trimestre);
      expect(entity.statut, StatutPeriode.ouverte);
      expect(entity.libelle, '1er trimestre');
      // Champs dates/courant absents → défauts sûrs.
      expect(entity.startDate, isNull);
      expect(entity.endDate, isNull);
      expect(entity.courant, isFalse);
    });

    test('clés wire alternatives acceptées (id/ordre/type/status/label)', () {
      final model = PeriodeScolaireModel.fromJson(const {
        'periodeScolaireId': 'p2',
        'order': '2',
        'decoupage': 'SEMESTER',
        'status': 'CLOTUREE',
        'label': 'Semestre 2',
      });
      final entity = model.toEntity();

      expect(entity.id, 'p2');
      expect(entity.ordre, 2);
      expect(entity.decoupage, Decoupage.semestre);
      expect(entity.statut, StatutPeriode.cloturee);
      expect(entity.libelle, 'Semestre 2');
    });

    test('id absent → FormatException (période inexploitable)', () {
      expect(
        () => PeriodeScolaireModel.fromJson(const {'ordre': 1}),
        throwsA(isA<FormatException>()),
      );
    });

    test('ordre absent → défaut 0 ; periodType inconnu → unknown', () {
      final entity = PeriodeScolaireModel.fromJson(const {
        'id': 'p3',
        'periodType': 'YEAR',
      }).toEntity();

      expect(entity.ordre, 0);
      expect(entity.decoupage, Decoupage.unknown);
      expect(entity.statut, StatutPeriode.unknown);
    });

    test('libellé vide → null (l\'UI composera T{n}/S{n})', () {
      final entity = PeriodeScolaireModel.fromJson(const {
        'id': 'p4',
        'ordre': 1,
        'libelle': '   ',
      }).toEntity();

      expect(entity.libelle, isNull);
    });
  });

  test('les étapes d\'une période, nommées par la grille', () {
    final periode = PeriodeScolaireModel.fromJson(const {
      'id': 'S1',
      'ordre': 1,
      'sousPeriodes': [
        {
          'sousPeriodeId': 'P1',
          'ordre': 1,
          'libelle': 'Étape 1',
          'libelleCourt': 'É1',
          'statut': 'CLOTUREE',
        },
        {'ordre': 2},
      ],
    }).toEntity();
    expect(periode.sousPeriodes, hasLength(1));
    expect(periode.sousPeriodes.single.intitule?.libelleCourt, 'É1');
    expect(periode.sousPeriodes.single.statut, StatutPeriode.cloturee);
  });

  test('un serveur ancien : aucune étape', () {
    expect(
      PeriodeScolaireModel.fromJson(const {'id': 'S1'}).toEntity().sousPeriodes,
      isEmpty,
    );
  });
}
