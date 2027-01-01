import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/chapitre_option.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/moyenne_eleve.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/sous_periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_publication.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';

/// Une classe de 18 élèves le mercredi 10 juin 2026, comme sur la maquette.
final suiviToday = DateTime.utc(2026, 6, 10);

const _names = [
  ('BOPE', 'ILUNGA', 'Glody'),
  ('ELONGO', 'KASEREKA', 'Merveille'),
  ('KABANGA', 'MUTOMBO', 'Jean-Philippe'),
  ('KALALA', 'NTUMBA', 'Grâce'),
  ('LUKUSA', 'TSHIBANGU', 'Dorcas'),
  ('MBUYI', 'KANKU', 'Christian'),
];

String _student(int i) => 's$i';

/// Une évaluation dont les [points] sont ceux des premiers élèves ; `null` :
/// absence justifiée.
TrackedEvaluation tracked(
  String id, {
  required TypeEvaluation type,
  required String titre,
  required DateTime date,
  double max = 20,
  int poids = 1,
  List<double?> points = const [],
  bool brouillon = false,
  bool published = false,
  String? sousPeriodeId = 'p4',
  String? refus,
  bool arrete = false,
  List<String> chapitres = const ['k7a-c1'],
}) => TrackedEvaluation(
  id: id,
  coursId: 'k7a',
  type: type,
  titre: titre,
  date: date,
  maxPoints: max,
  poids: poids,
  sousPeriodeId: type == TypeEvaluation.examen ? null : sousPeriodeId,
  periodeScolaireId: type == TypeEvaluation.examen ? 'sem2' : null,
  chapitreIds: chapitres,
  dureeMinutes: 45,
  brouillon: brouillon,
  rejectionCode: refus,
  coursArrete: arrete,
  publications: published
      ? EvaluationPublications(
          sujet: PublicationEtat(publishedAt: date),
          notes: PublicationEtat(publishedAt: date),
        )
      : EvaluationPublications.none,
  statuts: {
    for (final (i, p) in points.indexed)
      _student(i): p == null ? StatutNote.absentJustifie : StatutNote.notee,
  },
  marks: EvaluationMarks.of(
    [
      for (final (i, p) in points.indexed)
        (
          studentId: _student(i),
          statut: p == null ? StatutNote.absentJustifie : StatutNote.notee,
          points: p,
        ),
    ],
    students: {for (var i = 0; i < 18; i++) _student(i)},
    maxPoints: max,
  ),
);

final _full = [for (var i = 0; i < 18; i++) 6.0 + i % 9 * 1.5];

final _evaluations = [
  tracked(
    'e1',
    type: TypeEvaluation.interro,
    titre: 'Interrogation sur les fractions',
    date: DateTime.utc(2026, 5, 20),
    points: _full,
    published: true,
  ),
  tracked(
    'e2',
    type: TypeEvaluation.devoir,
    titre: 'Devoir : problèmes sur les fractions',
    date: DateTime.utc(2026, 5, 28),
    max: 10,
    points: [for (final p in _full) p / 2],
  ),
  tracked(
    'e3',
    type: TypeEvaluation.interro,
    titre: 'Interrogation sur les nombres décimaux et leurs opérations',
    date: DateTime.utc(2026, 6, 5),
    points: [..._full.take(10), null],
  ),
  tracked(
    'e4',
    type: TypeEvaluation.interro,
    titre: 'Interrogation sur les angles',
    date: DateTime.utc(2026, 6, 12),
  ),
  tracked(
    'e5',
    type: TypeEvaluation.devoir,
    titre: 'Devoir de révision',
    date: DateTime.utc(2026, 6, 15),
    brouillon: true,
    chapitres: const [],
  ),
];

CourseTracking course(
  String id,
  String name,
  int tone, {
  List<TrackedEvaluation>? evaluations,
  DateTime? arreteLe,
}) {
  final all = evaluations ?? _evaluations;
  final students = [
    for (final (i, (last, middle, first)) in _names.indexed)
      MoyenneEleve(
        studentId: _student(i),
        lastName: last,
        middleName: middle,
        firstName: first,
        moyenne: i == 5 ? null : const [72.4, 65.0, 65.3, 48.0, 81.0][i],
      ),
  ];
  CoursePeriod period(String id, int ordre, {bool closed = false}) =>
      CoursePeriod(
        id: id,
        isExam: false,
        ordre: ordre,
        closed: closed,
        start: DateTime.utc(2026, ordre + 1, 10),
        end: DateTime.utc(2026, ordre + 2, ordre == 4 ? 30 : 9),
        average: closed || all.isEmpty ? null : 63.4,
        gradedStudents: 17,
        above50: 13,
        students: closed ? const [] : students,
        evaluations: closed ? const [] : all,
      );
  return CourseTracking(
    coursId: id,
    classroomId: 'c$id',
    className: name,
    room: 'Salle ${12 + tone}',
    levelCode: name.substring(0, 1),
    toneIndex: tone,
    branche: 'Mathématiques',
    students: 18,
    semesters: [
      CourseSemester(
        id: 'sem1',
        ordre: 1,
        closed: true,
        periods: [
          period('p1', 1, closed: true),
          period('p2', 2, closed: true),
          const CoursePeriod(id: 'sem1', isExam: true, ordre: 1, closed: true),
        ],
      ),
      CourseSemester(
        id: 'sem2',
        ordre: 2,
        closed: false,
        periods: [
          period('p3', 3, closed: true),
          period('p4', 4),
          const CoursePeriod(id: 'sem2', isExam: true, ordre: 2, closed: false),
        ],
      ),
    ],
    detail: CoursNotationDetail(
      coursId: id,
      classroomId: 'c$id',
      brancheNom: 'Mathématiques',
      effectif: 18,
      arreteLe: arreteLe,
      periodes: const [
        PeriodeNotation(
          periodeScolaireId: 'sem1',
          ordre: 1,
          statut: StatutPeriode.cloturee,
          sousPeriodes: [],
        ),
        PeriodeNotation(
          periodeScolaireId: 'sem2',
          ordre: 2,
          statut: StatutPeriode.ouverte,
          sousPeriodes: [
            SousPeriodeNotation(
              sousPeriodeId: 'p4',
              ordre: 2,
              statut: StatutPeriode.ouverte,
              nombreElevesNotes: 0,
              nombreEleves50: 0,
              moyennesEleves: [],
              evaluationsParType: [],
            ),
          ],
        ),
      ],
      chapitresDisponibles: [
        ChapitreOption(id: '$id-c1', titre: 'Les fractions', ordre: 1),
        ChapitreOption(id: '$id-c2', titre: 'Les angles', ordre: 2),
      ],
    ),
  );
}

final suiviCourses = [
  course('k7a', '7e CTEB A', 0),
  course('k7b', '7e CTEB B', 1, evaluations: _evaluations.take(1).toList()),
  course('k8a', '8e CTEB A', 2, evaluations: const []),
];

/// La même école, le premier cours arrêté par la direction.
final suiviStopped = suiviReady.copyWith(
  courses: [
    course(
      'k7a',
      '7e CTEB A',
      0,
      arreteLe: suiviToday,
      evaluations: [
        tracked(
          'e3',
          type: TypeEvaluation.interro,
          titre: 'Interrogation sur les angles',
          date: DateTime.utc(2026, 6, 5),
          points: _full.take(10).toList(),
          arrete: true,
        ),
      ],
    ),
    ...suiviCourses.skip(1),
  ],
);

final suiviReady = EvaluationsState(
  today: suiviToday,
  status: EvaluationsStatus.ready,
  courses: suiviCourses,
);
