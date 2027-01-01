import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/evaluation_input_model.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/sujet/sujet_codecs.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/chapitre_option.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation_groupe.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation_summary.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/examen_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/ligne_bareme_plafonds.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/sous_periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_saisie_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';

typedef _Json = Map<dynamic, dynamic>;

/// Une période ouverte du fil, avec ce que la direction y voit déjà.
typedef _Period = ({
  CoursePeriod period,
  String semesterId,
  List<TrackedEvaluation> evaluations,
});

/// Les gestes de la direction sur le fil. La préparation se lit dans les
/// entités de l'assistant de l'enseignant : c'est le même assistant.
abstract final class EvaluationWritesWire {
  static EvaluationPreparation preparation(Object? body, {int semesters = 2}) {
    final json = body is Map ? body : throw const FormatException('Objet');
    final today = DateTime.tryParse(json.day('aujourdhui') ?? '');
    final raw = json['cours'];
    if (today == null || raw is! List || raw.isEmpty) {
      throw const FormatException('Préparation incomplète');
    }
    final courses = <CourseTracking>[];
    final days = <String, List<DateTime>>{};
    for (final (index, item) in raw.indexed) {
      final course = item is Map ? _course(item, index, semesters) : null;
      if (course == null) {
        // Sans le cours demandé, l'assistant s'ouvrirait sur un autre.
        if (index == 0) throw const FormatException('Cours illisible');
        continue;
      }
      courses.add(course);
      days[course.coursId] = [
        for (final day in (item as Map)['jours'] as List? ?? const [])
          ?_day(day),
      ];
    }
    return EvaluationPreparation(today: today, courses: courses, days: days);
  }

  static Map<String, Object?> creation(List<NewEvaluation> evaluations) => {
    'evaluations': [
      for (final (:id, :courseId, :request, :questions) in evaluations)
        {
          'coursId': courseId,
          'evaluation': EvaluationInputModel(
            id: id,
            coursId: courseId,
            type: request.type.toApiValue(),
            date: request.date,
            maxPoints: request.maxPoints,
            poids: request.poids ?? 1,
            sousPeriodeId: request.sousPeriodeId,
            periodeScolaireId: request.periodeScolaireId,
            chapitreIds: request.chapitreIds,
            titre: request.titre,
            dureeMinutes: request.cadre.dureeMinutes,
            programme: request.cadre.programme,
            consignes: request.cadre.consignes,
            remise: request.cadre.remise,
            brouillon: request.brouillon,
            sourceEvaluationId: request.sourceEvaluationId,
            variante: request.variante,
          ).toJson(),
          'questions': SujetCodecs.questionsToJson(questions),
        },
    ],
  };

  /// Un champ absent est vidé : tous partent.
  static Map<String, Object?> change(int version, EvaluationChange change) {
    final (:fiche, :cadre, :maxPoints, :questions) = change;
    return {
      'version': version,
      'type': fiche.type.toApiValue(),
      'date': DateOnlyJsonHelper.toJson(fiche.date),
      'poids': fiche.poids,
      'sousPeriodeId': fiche.sousPeriodeId,
      'periodeScolaireId': fiche.periodeScolaireId,
      'titre': fiche.titre,
      'chapitreIds': fiche.chapitreIds,
      'dureeMinutes': cadre.dureeMinutes,
      'programme': cadre.programme,
      'consignes': cadre.consignes,
      'maxPoints': maxPoints,
      'questions': SujetCodecs.questionsToJson(questions),
      if (fiche.type == TypeEvaluation.devoir) ...?cadre.remise?.toJson(),
    };
  }

  static List<EvaluationSheet> created(Object? body) => [
    if (body is Map && body['evaluations'] is List)
      for (final item in body['evaluations'] as List)
        ClassEvaluationsWire.evaluation(item),
  ];

  static CourseTracking? _course(_Json json, int index, int semesters) {
    final id = json.text('id');
    final branch = json.text('branche');
    final room = json['classe'];
    final roomId = room is Map ? room.text('id') : null;
    final roomName = room is Map ? room.text('nom') : null;
    if (id == null || branch == null || roomId == null || roomName == null) {
      return null;
    }
    final students = (room as Map).integer('effectif') ?? 0;
    final periods = [
      for (final p in json['periodes'] as List? ?? const [])
        if (p is Map) ?_period(p, id),
    ];
    final ids = {for (final p in periods) p.semesterId}.toList();
    return CourseTracking(
      coursId: id,
      classroomId: roomId,
      className: roomName,
      // Le serveur n'envoie que les classes d'un même niveau.
      levelCode: '',
      toneIndex: index,
      branche: branch,
      students: students,
      semesters: [
        for (final (rank, semester) in ids.indexed)
          CourseSemester(
            id: semester,
            ordre: rank + 1,
            closed: false,
            periods: [
              for (final p in periods)
                if (p.semesterId == semester) p.period,
            ],
          ),
      ],
      detail: CoursNotationDetail(
        coursId: id,
        classroomId: roomId,
        brancheNom: branch,
        effectif: students,
        plafonds: LigneBaremePlafonds(
          maxJournalierParSousPeriode: json.integer('maxPeriode') ?? 0,
          maxExamenParPeriodeScolaire: json.integer('maxExamen') ?? 0,
        ),
        chapitresDisponibles: [
          for (final (rank, c)
              in (json['chapitres'] as List? ?? const []).indexed)
            if (c is Map && c.text('id') != null)
              ChapitreOption(
                id: c.text('id')!,
                titre: c.text('titre') ?? '',
                ordre: rank + 1,
              ),
        ],
        periodes: [
          for (final (rank, semester) in ids.indexed)
            _semester(semester, rank + 1, [
              for (final p in periods)
                if (p.semesterId == semester) p,
            ]),
          // Les semestres clôturés ne viennent pas, mais ils comptent : deux
          // font des semestres, trois des trimestres.
          for (var i = ids.length; i < semesters; i++)
            const PeriodeNotation(
              periodeScolaireId: '',
              ordre: 0,
              statut: StatutPeriode.cloturee,
              sousPeriodes: [],
              intituleExamen: ColonneExamen.absente(),
            ),
        ],
      ),
    );
  }

  static _Period? _period(_Json json, String courseId) {
    final id = json.text('id');
    final semester = json.text('periodeScolaireId');
    if (id == null || semester == null) return null;
    final exam = json.flag('examen') ?? false;
    final evaluations = [
      for (final e in json['evaluations'] as List? ?? const [])
        if (e is Map)
          if ((e.text('id'), _day(e['date'])) case (
            final evaluation?,
            final date?,
          ))
            TrackedEvaluation(
              id: evaluation,
              coursId: courseId,
              type: TypeEvaluationX.fromApiValue(e.text('type')),
              date: date,
              maxPoints: 0,
              poids: 1,
            ),
    ];
    return (
      semesterId: semester,
      evaluations: evaluations,
      period: CoursePeriod(
        id: id,
        isExam: exam,
        ordre: json.integer('ordre') ?? 1,
        intitule: IntituleColonne.of(json.text('libelle'), null),
        closed: false,
        start: _day(json['debut']),
        end: _day(json['fin']),
        evaluations: evaluations,
      ),
    );
  }

  static PeriodeNotation _semester(String id, int rank, List<_Period> periods) {
    final exam = periods.where((p) => p.period.isExam).firstOrNull;
    final taken = exam?.evaluations.firstOrNull;
    return PeriodeNotation(
      periodeScolaireId: id,
      ordre: exam?.period.ordre ?? rank,
      statut: StatutPeriode.ouverte,
      intituleExamen: exam == null
          ? const ColonneExamen.absente()
          : const ColonneExamen.inconnue(),
      examen: taken == null
          ? null
          : ExamenNotation(
              evaluationId: taken.id,
              date: taken.date,
              poids: taken.poids,
              maxPoints: taken.maxPoints,
              statutSaisie: StatutSaisieEvaluation.nonSaisie,
              pourcentageSaisie: 0,
            ),
      sousPeriodes: [
        for (final p in periods)
          if (!p.period.isExam)
            SousPeriodeNotation(
              sousPeriodeId: p.period.id,
              ordre: p.period.ordre,
              statut: StatutPeriode.ouverte,
              nombreElevesNotes: 0,
              nombreEleves50: 0,
              moyennesEleves: const [],
              intitule: p.period.intitule,
              evaluationsParType: [
                for (final type in {for (final e in p.evaluations) e.type})
                  EvaluationGroupe(
                    type: type,
                    evaluations: [
                      for (final e in p.evaluations)
                        if (e.type == type)
                          EvaluationSummary(
                            id: e.id,
                            type: type,
                            chapitres: const [],
                            date: e.date,
                            maxPoints: e.maxPoints,
                            poids: e.poids,
                            statutSaisie: StatutSaisieEvaluation.nonSaisie,
                            pourcentageSaisie: 0,
                          ),
                    ],
                  ),
              ],
            ),
      ],
    );
  }

  /// Un jour, sans heure ni fuseau.
  static DateTime? _day(Object? raw) {
    final day = raw is String ? DateTime.tryParse(raw) : null;
    return day == null ? null : DateTime.utc(day.year, day.month, day.day);
  }
}
