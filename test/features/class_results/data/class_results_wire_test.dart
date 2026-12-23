import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

import '../fixtures/class_results_fixtures.dart';
import '../fixtures/class_results_rich.dart';

void main() {
  group('page de la classe (§3)', () {
    final page = ClassResultsWire.classResults(classResultsJson());

    test('en-tête : provisoire, motifs, cibles offertes, place au niveau', () {
      final h = page.entete;
      expect(h.classe, '7e A');
      expect(h.rythme, ResultsRythme.trimester);
      expect(h.cibleKey, 'TRIMESTER:PERIODE:2');
      expect(h.provisoire, isTrue);
      expect(h.nonClasses, 1);
      expect(h.motifs, hasLength(1), reason: 'un code inconnu est ignoré');
      expect(h.motifs.single.code, ResultsMotifCode.examenIncomplet);
      expect(h.motifs.single.saisis, 5);
      expect(h.motifs.single.total, 8);
      expect(h.unreturnedExam, isNull);
      expect(h.ciblesOffertes, hasLength(4));
      expect(h.option('TRIMESTER:SOUS_PERIODE:6')!.selectable, isFalse);
      expect(h.option('ANNEE')!.code, isNull);
      expect(h.placeNiveau!.place, 2);
      expect(h.placeNiveau!.moyenneNiveau, 58.10);
      expect(h.comparaison!.code, 'T1');
      expect(h.situationAt, DateTime.utc(2027, 4, 15, 9, 12, 3));
    });

    test('colonnes : l’examen porte saisis / total et se dit incomplet', () {
      expect(page.colonnes.map((c) => c.code), ['P3', 'P4', 'Ex. T2']);
      final exam = page.colonnes.last;
      expect(exam.type, ClassResultsColumnType.examen);
      expect(exam.incomplete, isTrue);
      expect(exam.fige, isFalse);
      expect(page.colonnes.first.fige, isTrue);
    });

    test('élève classé : mention, évolution, colonnes nulles gardées', () {
      final s = page.eleves.first;
      expect(s.identite.fullName, 'MBAYA NUMBI Emmanuel');
      expect(s.identite.genre, ClassroomMemberGender.male);
      expect(s.mention, ResultsMention.distinction);
      expect(s.place, 2);
      expect(s.colonnes['TRIMESTER:EXAMEN:2'], isNull);
      expect(s.colonnes.containsKey('TRIMESTER:EXAMEN:2'), isTrue);
      expect(s.evolution!.deltaPlaces, 1);
      expect(s.parcours, [61.0, null]);
      expect(s.parCours, {'lb-fra': 73.0}, reason: 'null = rien de compté');
    });

    test('non classé : tout à null, jamais 0', () {
      final s = page.eleves.last;
      expect(s.nonClasse, isTrue);
      expect(s.pourcentage, isNull);
      expect(s.place, isNull);
      expect(s.mention, isNull);
      expect(s.evolution, isNull);
      expect(s.identite.family, 'KABONGO');
      expect(page.classes, hasLength(1));
    });

    test('v2 : classes du niveau, enseignant et écart au niveau', () {
      final rich = richClassResults();
      expect(rich.classesNiveau.map((c) => c.classe), ['7e A', '7e B']);
      expect(rich.classesNiveau.last.moyenne, 61.0);
      expect(rich.cours.first.enseignant, 'Enseignant 0');
      expect(rich.cours.first.ecartNiveau, -2.0);
      expect(rich.cours.last.enseignant, isNull);
      expect(rich.cours.last.moyenneNiveau, isNull);
    });

    test('une copie d’avant la v2 se lit encore', () {
      expect(page.classesNiveau, isEmpty);
      expect(page.cours.single.moyenneNiveau, isNull);
      expect(page.cours.single.elevesNotes, 0);
    });

    test('frise, cours et répartition', () {
      expect(page.frise.cases.map((c) => c.code), ['P3', 'P4']);
      expect(page.cours.single.sousLaMoitie, 3);
      expect(page.repartition.single.procheReussite, isTrue);
      expect(page.parcours.last.statut, ResultsStatut.aVenir);
    });

    test('un en-tête sans classroomId lève : erreur plutôt que page vide', () {
      final json = classResultsJson();
      (json['entete'] as Map).remove('classroomId');
      expect(
        () => ClassResultsWire.classResults(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('mentions : les cinq codes, rien d’autre', () {
      expect(ResultsMention.fromWire('PASSABLE'), ResultsMention.passable);
      expect(
        ResultsMention.fromWire('PLUS_GRANDE_DISTINCTION'),
        ResultsMention.plusGrandeDistinction,
      );
      expect(ResultsMention.fromWire(null), isNull);
      expect(ResultsMention.fromWire('AJOURNE'), isNull);
    });
  });

  group('fiche de l’élève (§4)', () {
    final sheet = ClassResultsWire.sheet(classResultsSheetJson());

    test('élève, progression et bulletin', () {
      expect(sheet.eleve.classes, 10);
      expect(sheet.eleve.ecartClasse, 16.93);
      expect(sheet.progression.single.place, 4);
      expect(sheet.bulletinScelle, isFalse);
      expect(sheet.bulletinId, isNull);
    });

    test('colonnes du cours : null = rien de compté, 0 = vrai zéro', () {
      final cols = sheet.cours.single.colonnes;
      expect(cols['TRIMESTER:SOUS_PERIODE:3']!.obtenu, 15);
      expect(cols['TRIMESTER:SOUS_PERIODE:4']!.obtenu, 0);
      expect(cols.containsKey('TRIMESTER:EXAMEN:2'), isTrue);
      expect(cols['TRIMESTER:EXAMEN:2'], isNull);
    });
  });
}
