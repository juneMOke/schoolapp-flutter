import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_saisie_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation_summary.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation_groupe.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/sous_periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/examen_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/ligne_bareme_plafonds.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/eval_creation_rules.dart';

EvalCreationRules _rules(ColonneExamen examen) => EvalCreationRules(
  detail: CoursNotationDetail(
    coursId: 'c',
    classroomId: 'cl',
    brancheNom: 'Maths',
    effectif: 1,
    periodes: [
      for (final ordre in [1, 2])
        PeriodeNotation(
          periodeScolaireId: 'p$ordre',
          ordre: ordre,
          statut: StatutPeriode.ouverte,
          sousPeriodes: const [],
          intituleExamen: examen,
        ),
    ],
  ),
  type: TypeEvaluation.interro,
  periodeId: 'p1',
  sousPeriodeId: null,
  date: null,
);

void main() {
  test('en ligne, sans plafonds : intituleExamen null grise l\'examen', () {
    expect(_rules(const ColonneExamen.absente()).disabledTypes, {
      TypeEvaluation.examen,
    });
  });

  test('serveur ancien ou examen nommé : rien de grisé', () {
    expect(_rules(const ColonneExamen.inconnue()).disabledTypes, isEmpty);
    expect(
      _rules(
        const ColonneExamen.nommee(
          IntituleColonne(libelle: 'Examen', libelleCourt: 'Exam.'),
        ),
      ).disabledTypes,
      isEmpty,
    );
  });

  test('cours déclaré « sans examen » sur une période : elle seule refuse', () {
    EvalCreationRules on(String periodeId) => EvalCreationRules(
      detail: CoursNotationDetail(
        coursId: 'c',
        classroomId: 'cl',
        brancheNom: 'Maths',
        effectif: 1,
        periodes: [
          for (final (id, examen) in [
            ('p1', const ColonneExamen.absente()),
            ('p2', const ColonneExamen.inconnue()),
          ])
            PeriodeNotation(
              periodeScolaireId: id,
              ordre: 1,
              statut: StatutPeriode.ouverte,
              sousPeriodes: const [],
              intituleExamen: examen,
            ),
        ],
      ),
      type: TypeEvaluation.examen,
      periodeId: periodeId,
      sousPeriodeId: null,
      date: null,
    );

    expect(on('p1').isExamenAbsent, isTrue);
    expect(on('p1').isTargetOpen, isFalse);
    expect(on('p2').isTargetOpen, isTrue);
  });

  group('un seul examen par semestre', () {
    final day = DateTime.utc(2027, 1, 14);
    EvalCreationRules rules(TypeEvaluation type, {String? refused}) =>
        EvalCreationRules(
          detail: CoursNotationDetail(
            coursId: 'c',
            classroomId: 'cl',
            brancheNom: 'Maths',
            effectif: 1,
            plafonds: const LigneBaremePlafonds(
              maxJournalierParSousPeriode: 1,
              maxExamenParPeriodeScolaire: 40,
            ),
            periodes: [
              PeriodeNotation(
                periodeScolaireId: 's1',
                ordre: 1,
                statut: StatutPeriode.ouverte,
                examen: ExamenNotation(
                  evaluationId: 'x',
                  date: day,
                  poids: 1,
                  maxPoints: 40,
                  statutSaisie: StatutSaisieEvaluation.nonSaisie,
                  pourcentageSaisie: 0,
                  rejectionCode: refused,
                ),
                sousPeriodes: [
                  SousPeriodeNotation(
                    sousPeriodeId: 'p1',
                    ordre: 1,
                    statut: StatutPeriode.ouverte,
                    nombreElevesNotes: 0,
                    nombreEleves50: 0,
                    moyennesEleves: const [],
                    evaluationsParType: [
                      EvaluationGroupe(
                        type: TypeEvaluation.interro,
                        evaluations: [
                          for (final id in ['a', 'b'])
                            EvaluationSummary(
                              id: id,
                              type: TypeEvaluation.interro,
                              chapitres: const [],
                              date: day,
                              maxPoints: 10,
                              poids: 1,
                              statutSaisie: StatutSaisieEvaluation.nonSaisie,
                              pourcentageSaisie: 0,
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          type: type,
          periodeId: 's1',
          sousPeriodeId: 'p1',
          date: day,
        );

    test('le deuxième est refusé, même sur un examen de 40 points', () {
      expect(rules(TypeEvaluation.examen).isTargetOpen, isFalse);
    });

    test('un examen refusé par le serveur laisse la place', () {
      expect(
        rules(TypeEvaluation.examen, refused: 'PERIOD_CLOSED').isTargetOpen,
        isTrue,
      );
    });

    test('les interrogations du même jour ne se comptent pas', () {
      expect(rules(TypeEvaluation.interro).isTargetOpen, isTrue);
    });
  });
}
