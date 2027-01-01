import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

import 'palmares_v1_fixtures.dart';

void main() {
  group('proclamation (§2)', () {
    final value = PalmaresV1Wire.proclamation(proclamationJson());

    test('en-tête au périmètre, motifs agrégés avec leurs classes', () {
      final h = value.entete;
      expect(h.base.scope, ResultsScope.level);
      expect(h.base.scopeId, 'l7');
      expect(h.base.cibleKey, 'TRIMESTER:PERIODE:2');
      expect(h.base.cibleStatut, ResultsStatut.provisoire);
      expect(h.provisoire, isTrue);
      expect(h.classes, 3);
      expect(h.cibleCode, 'T2');
      expect(h.motifs, hasLength(2));
      final exam = h.motifs.first;
      expect(exam.code, ResultsMotifCode.examenIncomplet);
      expect(exam.classes.single.classe, '7e A');
      expect(exam.classes.single.saisis, 5);
      expect(exam.classes.single.total, 8);
      // Le motif informatif ne compte pas parmi ce qui rend provisoire.
      expect(h.blocking, hasLength(1));
    });

    test('un motif au code inconnu est ignoré', () {
      final json = proclamationJson();
      (json['entete'] as Map)['motifs'] = [
        {'code': 'NOUVEAU_MOTIF', 'cibleKey': 'X'},
      ];
      expect(PalmaresV1Wire.proclamation(json).entete.motifs, isEmpty);
    });

    test('classes du niveau : lues, absentes chez un ancien serveur', () {
      expect(value.classesNiveau, isEmpty);
      final json = proclamationJson()
        ..['classesNiveau'] = [
          {'classroomId': 'c1', 'classe': '7e A', 'provisoire': true},
        ];
      final rooms = PalmaresV1Wire.proclamation(json).classesNiveau;
      expect(rooms.single.classroomId, 'c1');
    });

    test('frise du tableau de bord', () {
      expect(value.frises.single.groupes.single.cases, hasLength(2));
    });

    test('bloc de classe : chiffres, statut propre, lignes', () {
      final b = value.blocs.single;
      expect(b.classe, '7e A');
      expect(b.niveau, '7ème (CTEB)');
      expect(b.cycle, 'Éducation de base');
      expect(b.provisoire, isTrue);
      expect(b.motifs.single.saisis, 5);
      expect(b.moyenneClasse, 55.2);
      expect(b.reussites, 5);
      expect(b.classes, hasLength(3));
      expect(b.unranked, hasLength(1));
      final first = b.eleves.first;
      expect(first.eleve.fullName, 'TSHALA KASONGO Sarah');
      expect(first.eleve.genre, ClassroomMemberGender.female);
      expect(first.mention, ResultsMention.distinction);
      expect(first.decision, isNull);
      expect(b.eleves[1].exAequo, isTrue);
      expect(b.eleves[2].mention, isNull, reason: 'sous le seuil');
    });

    test('non classé : rien ne se montre, même envoyé par erreur', () {
      final nc = value.blocs.single.unranked.single;
      expect(nc.place, isNull);
      expect(nc.pourcentage, isNull);
      expect(nc.mention, isNull);
      expect(nc.decision, isNull);
    });

    test('décision sur l’année, en chaîne ou inconnue', () {
      final json = proclamationJson();
      final eleves = ((json['blocs'] as List).single as Map)['eleves'] as List;
      (eleves[0] as Map)['decision'] = 'PASSE';
      (eleves[1] as Map)['decision'] = 'AJOURNE';
      (eleves[2] as Map)['pourcentage'] = '46.10';
      final b = PalmaresV1Wire.proclamation(json).blocs.single;
      expect(b.eleves[0].decision, PalmaresDecision.passe);
      expect(b.eleves[1].decision, isNull);
      expect(b.eleves[2].pourcentage, 46.1);
    });

    test('bloc sans classroomId sauté ; en-tête illisible levé', () {
      final json = proclamationJson();
      (json['blocs'] as List).add({'classe': '7e Z'});
      expect(PalmaresV1Wire.proclamation(json).blocs, hasLength(1));
      expect(
        () => PalmaresV1Wire.proclamation({'blocs': []}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('grille enrichie (§3)', () {
    final value = PalmaresWire.parse(gridJson());

    test('en-tête v1', () {
      final e = value.entete;
      expect(e.cibleKey, 'TRIMESTER:PERIODE:2');
      expect(e.cibleStatut, ResultsStatut.provisoire);
      expect(e.ciblesOffertes, hasLength(1));
      expect(e.provisoire, isTrue);
      expect(e.motifs.single.code, ResultsMotifCode.examenIncomplet);
      expect(e.moyenneClasse, 55.2);
      expect(e.reussites, 5);
      expect(e.niveau, '7ème (CTEB)');
    });

    test('branche : max de la classe et statistiques', () {
      final br = value.branches.single;
      expect(br.max, 80);
      expect(br.moyenneClasse, 58.2);
      expect(br.sousLaMoitie, 3);
      expect(br.moyennePoints, 46.56);
    });

    test('case : max propre à l’élève, %, point or', () {
      final first = value.eleves.first;
      final c = first.caseOf('fr');
      expect(c.total, 68);
      expect(c.max, 80);
      expect(c.pourcentage, 85);
      expect(c.meilleure, isTrue);
      expect(first.max, 440);
      expect(first.mention, ResultsMention.distinction);
      final partial = value.eleves[1].caseOf('fr');
      expect(partial.max, 40, reason: '« 34 /40 »');
      expect(partial.meilleure, isFalse);
    });

    test('non classé : pas de point or ni de mention', () {
      final nc = value.eleves.last;
      expect(nc.nonClasse, isTrue);
      expect(nc.caseOf('fr').counted, isFalse);
      expect(nc.caseOf('fr').meilleure, isFalse);
      expect(nc.mention, isNull);
      expect(nc.max, isNull);
    });

    test('un serveur d’avant la v1 reste lisible', () {
      final legacy = PalmaresWire.parse(legacyGridJson());
      expect(legacy.entete.cibleKey, isNull);
      expect(legacy.entete.provisoire, isFalse);
      expect(legacy.eleves.single.caseOf('fr').total, 12);
      expect(legacy.eleves.single.caseOf('fr').max, isNull);
    });
  });

  group('branches (§4)', () {
    final value = PalmaresV1Wire.branches(branchesJson());

    test('une grille, ses classes, ses branches dans l’ordre', () {
      final g = value.grilles.single;
      expect(g.classes.map((c) => c.classe), ['7e A', '7e B']);
      final fr = g.branches.single;
      expect(fr.libelle, 'Français');
      expect(fr.partie, 'Langues');
      expect(fr.moyenne, 55.4);
      expect(fr.sousLaMoitie, 9);
      expect(fr.laureats.single.classe, '7e A');
      expect(fr.laureats.single.eleve.genre, ClassroomMemberGender.male);
      expect(fr.classement, hasLength(2));
      expect(fr.classement.last.exAequo, isFalse);
    });
  });

  group('meilleurs (§5)', () {
    final value = PalmaresV1Wire.leaders(leadersJson());

    test('sections nommées et classement sur le niveau', () {
      expect(value.entete.classementSur?.scope, ResultsScope.level);
      expect(value.entete.classementSur?.libelle, '7ème (CTEB)');
      expect(value.principale.single.classe, '7e B');
      expect(value.principale.single.mention, ResultsMention.grandeDistinction);
      expect(value.parCycle.single.id, 'c1');
      expect(value.parNiveau.single.id, 'l1');
      expect(value.parNiveau.single.cycleId, 'c1');
    });
  });

  test('PDF de la grille : affichage ajouté à la cible', () {
    const q = PalmaresQuery(classroomId: 'k', cibleKey: 'ANNEE');
    expect(q.toPdfQuery(PalmaresGridDisplay.notes), {
      'classroomId': 'k',
      'cibleKey': 'ANNEE',
      'affichage': 'NOTES',
    });
  });
}
