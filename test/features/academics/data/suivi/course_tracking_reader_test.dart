import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_ref_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/academics_cours_pull_repository_impl.dart'
    show kAcademicsCoursBootstrapPrefix;
import 'package:school_app_flutter/features/academics/data/repositories/offline/course_offline_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/evaluation_offline_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/grades_referential_pull_repository_impl.dart'
    show kGradesReferentialResource;
import 'package:school_app_flutter/features/academics/data/suivi/course_tracking_reader.dart';
import 'package:school_app_flutter/features/academics/data/suivi/tracked_evaluation_reader.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_local_data_source.dart';
import 'package:school_app_flutter/features/cotes/data/datasources/ref_cote_cours_local_data_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../core/offline/offline_full_test_db.dart';

class _Online extends Mock implements CourseRepository {}

class _Id implements IdGenerator {
  const _Id();
  @override
  String newId() => 'x';
}

/// Une classe de deux élèves, un cours, une période datée et un examen.
void main() {
  late Database db;
  late CourseTrackingReader reader;
  final today = DateTime.utc(2026, 6, 10);

  setUp(() async {
    db = await openFullOfflineDb();
    final local = AcademicsLocalDataSource(db);
    final ref = AcademicsRefLocalDataSource(db);
    final meta = SyncMetaDao(db);
    final classrooms = ClassroomLocalDataSource(db);
    for (final key in [
      kAcademicsCoursBootstrapPrefix,
      kGradesReferentialResource,
    ]) {
      await meta.setCursor(key, cursor: 'DONE', syncedAt: 1);
    }
    final user = CurrentUserContext()..set(null, schoolId: 's');
    reader = CourseTrackingReader(
      courses: CourseOfflineRepositoryImpl(
        online: _Online(),
        academicsLocalDataSource: local,
        academicsRefLocalDataSource: ref,
        classroomLocalDataSource: classrooms,
        evaluationRepository: EvaluationOfflineRepositoryImpl(
          localDataSource: local,
          idGenerator: const _Id(),
          now: () => 1,
        ),
        syncMetaDao: meta,
        referentialDao: EnrollmentReferentialDao(db),
        currentUser: user,
        coteLocalDataSource: RefCoteCoursLocalDataSource(db),
      ),
      evaluations: TrackedEvaluationReader(
        db,
        academics: local,
        classrooms: classrooms,
      ),
      academics: local,
      ref: ref,
      classes: () async => const [],
      currentUser: user,
    );
    await db.insert('ref_cours', {
      'id': 'co1',
      'classroom_id': 'c1',
      'ligne_bareme_id': 'lb1',
      'synced_at': 1,
    });
    await db.insert('ref_classrooms', {
      'id': 'c1',
      'academic_year_id': 'ay',
      'school_level_group_id': 'g1',
      'name': '7e CTEB A',
      'total_count': 2,
    });
    for (final s in ['s1', 's2']) {
      await db.insert('ref_classroom_members', {
        'id': 'm-$s',
        'classroom_id': 'c1',
        'academic_year_id': 'ay',
        'student_id': s,
        'student_first_name': 'A',
        'student_last_name': 'B',
        'status': 'ACTIVE',
      });
    }
    await db.insert('ref_branche', {'id': 'b1', 'nom': 'Maths'});
    await db.insert('ref_ligne_bareme', {
      'id': 'lb1',
      'grille_id': 'g1',
      'rubrique_id': 'r1',
      'branche_id': 'b1',
      'ordre': 1,
      'max_journalier_par_sous_periode': 9,
      'max_examen_par_periode_scolaire': 1,
    });
    await db.insert('ref_periode', {
      'id': 'p1',
      'academic_year_id': 'ay',
      'school_level_group_id': 'g1',
      'ordre': 1,
      'statut': 'OUVERTE',
    });
    await db.insert('ref_sous_periode', {
      'id': 'sp1',
      'periode_scolaire_id': 'p1',
      'ordre': 1,
      'statut': 'OUVERTE',
    });
  });
  tearDown(() => db.close());

  Future<void> eval(
    String id,
    DateTime day, {
    String type = 'INTERRO',
    Map<String, Object?> extra = const {},
  }) => db.insert('evaluation', {
    'id': id,
    'cours_id': 'co1',
    'type': type,
    'eval_date': day.millisecondsSinceEpoch,
    'max_points': 20.0,
    'poids': 1,
    if (type == 'EXAMEN')
      'periode_scolaire_id': 'p1'
    else
      'sous_periode_id': 'sp1',
    'updated_at': 1,
    'sync_status': 'SYNCED',
    ...extra,
  });

  Future<void> note(
    String eval,
    String student, {
    double? points,
    String statut = 'NOTEE',
    String sync = 'SYNCED',
  }) => db.insert('note_evaluation', {
    'id': '$eval-$student',
    'evaluation_id': eval,
    'student_id': student,
    'points_obtenus': points,
    'statut': statut,
    'updated_at': 1,
    'sync_status': sync,
  });

  Future<CourseTracking> read() async =>
      (await reader.read()).getOrElse(() => fail('Left')).single;

  test('range chaque épreuve à sa période, examen compris', () async {
    await eval('i', DateTime.utc(2026, 6, 5));
    await eval('x', DateTime.utc(2026, 6, 22), type: 'EXAMEN');
    final course = await read();
    expect(
      [
        for (final p in course.periods)
          (p.isExam, p.evaluations.map((e) => e.id).join(',')),
      ],
      [(false, 'i'), (true, 'x')],
    );
    expect(course.nextOn(today)?.id, 'x');
    expect(course.students, 2);
  });

  test("compte les notes de la classe, sans celles d'un élève parti", () async {
    await eval('i', DateTime.utc(2026, 6, 5));
    await note('i', 's1', points: 15);
    await note('i', 'parti', points: 2);
    final e = (await read()).evaluations.single;
    expect((e.marks.entered, e.marks.expected), (1, 2));
    expect(e.marks.average, 15);
    expect(e.stageOn(today), EvaluationStage.toGrade);
  });

  test('un brouillon, puis son annonce par la première note', () async {
    await eval('i', DateTime.utc(2026, 6, 10), extra: {'brouillon': 1});
    expect((await read()).evaluations.single.stageOn(today).name, 'draft');
    await note('i', 's1', statut: 'EN_ATTENTE');
    expect((await read()).evaluations.single.isDraft, isTrue);
    await note('i', 's2', points: 10);
    final e = (await read()).evaluations.single;
    expect((e.isDraft, e.isLocked), (false, true));
  });
}
