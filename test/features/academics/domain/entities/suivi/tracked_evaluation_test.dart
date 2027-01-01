import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_publication.dart';

void main() {
  final today = DateTime(2027, 1, 12);

  TrackedEvaluation eval(
    int day, {
    int entered = 0,
    int expected = 3,
    bool brouillon = false,
    bool published = false,
    String? rejectionCode,
  }) => TrackedEvaluation(
    id: 'e$day',
    coursId: 'c',
    type: TypeEvaluation.interro,
    date: DateTime.utc(2027, 1, day),
    maxPoints: 10,
    poids: 1,
    brouillon: brouillon,
    rejectionCode: rejectionCode,
    marks: EvaluationMarks(entered: entered, expected: expected),
    publications: published
        ? EvaluationPublications(
            notes: PublicationEtat(publishedAt: DateTime.utc(2027, 1, 13)),
          )
        : EvaluationPublications.none,
  );

  group('où en est l’évaluation', () {
    void check(
      String name,
      TrackedEvaluation e,
      EvaluationStage stage, {
      bool todo = false,
      bool coming = false,
    }) => test(name, () {
      expect(e.stageOn(today), stage);
      expect(e.isTodoOn(today), todo);
      expect(e.isComingOn(today), coming);
    });

    check('demain', eval(13), EvaluationStage.upcoming, coming: true);
    check('aujourd’hui', eval(12), EvaluationStage.today, coming: true);
    check(
      'aujourd’hui, saisie commencée',
      eval(12, entered: 1),
      EvaluationStage.toGrade,
      todo: true,
    );
    check('hier', eval(11), EvaluationStage.toGrade, todo: true);
    check(
      'hier, tout saisi',
      eval(11, entered: 3),
      EvaluationStage.toPublish,
      todo: true,
    );
    check(
      'publiée, puis un élève arrive',
      eval(11, entered: 3, expected: 4, published: true),
      EvaluationStage.published,
    );
    check(
      'brouillon à venir',
      eval(20, brouillon: true),
      EvaluationStage.draft,
      coming: true,
    );
    check(
      'brouillon dont le jour est passé',
      eval(5, brouillon: true),
      EvaluationStage.draft,
      todo: true,
    );
    check(
      'une note saisie annonce le brouillon',
      eval(11, brouillon: true, entered: 1),
      EvaluationStage.toGrade,
      todo: true,
    );
    check(
      'refusée par le serveur',
      eval(11, rejectionCode: 'PERIOD_CLOSED'),
      EvaluationStage.refused,
    );
    check('classe vide', eval(11, expected: 0), EvaluationStage.toGrade);
  });

  test('les notes s’ouvrent le jour même, pas la veille', () {
    expect(eval(13).canGradeOn(today), isFalse);
    expect(eval(12).canGradeOn(today), isTrue);
    expect(eval(12, expected: 0).canGradeOn(today), isFalse);
  });

  test('absences : justifiée hors calcul, non justifiée à zéro', () {
    final marks = EvaluationMarks.of(
      const [
        (studentId: 'a', statut: StatutNote.notee, points: 8),
        (studentId: 'b', statut: StatutNote.absentJustifie, points: null),
        (studentId: 'c', statut: StatutNote.absentNonJustifie, points: null),
        (studentId: 'd', statut: StatutNote.enAttente, points: null),
        (studentId: 'parti', statut: StatutNote.notee, points: 10),
      ],
      students: const {'a', 'b', 'c', 'd', 'e'},
      maxPoints: 10,
    );
    expect((marks.entered, marks.expected, marks.missing), (3, 5, 2));
    expect(marks.average, 4);
    expect((marks.lowest, marks.highest), (0, 8));
    expect(marks.bands, {MarkBand.high: 1, MarkBand.low: 1});
    expect(marks.isComplete, isFalse);
  });

  test('la couleur suit le pourcentage affiché', () {
    expect(MarkBand.of(49.4), MarkBand.low);
    expect(MarkBand.of(49.5), MarkBand.middle);
    expect(MarkBand.of(69.4), MarkBand.middle);
    expect(MarkBand.of(69.6), MarkBand.high);
  });

  group('période', () {
    CoursePeriod period(List<TrackedEvaluation> e, {bool closed = false}) =>
        CoursePeriod(
          id: 'p',
          isExam: false,
          ordre: 1,
          closed: closed,
          evaluations: e,
        );

    test('une épreuve à venir ne compte pas dans la saisie', () {
      final p = period([eval(5, entered: 2), eval(20)]);
      expect((p.enteredOn(today), p.expectedOn(today)), (2, 3));
    });

    test('définitive : clôturée et tout saisi', () {
      expect(
        period([eval(5, entered: 3)], closed: true).isFinalOn(today),
        isTrue,
      );
      expect(
        period([eval(5, entered: 2)], closed: true).isFinalOn(today),
        isFalse,
      );
      expect(period([eval(5, entered: 3)]).isFinalOn(today), isFalse);
    });
  });
}
