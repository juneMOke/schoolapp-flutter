import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_courses_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/next_sessions.dart';

class TeacherCoursesRepositoryImpl implements TeacherCoursesRepository {
  final TeacherCoursesReader _reader;
  final TeacherChapterDao _dao;
  final ChapitreChildrenRepository _resources;
  final Future<Either<Failure, WeeklyTimetable>> Function(String yearId)
  _timetable;
  final Future<Set<String>> Function() _closedDays;
  final CurrentUserContext _currentUser;
  final String Function() _newId;
  final SyncEngine? _syncEngine;
  final Clock _now;

  const TeacherCoursesRepositoryImpl({
    required TeacherCoursesReader reader,
    required TeacherChapterDao dao,
    required ChapitreChildrenRepository resources,
    required Future<Either<Failure, WeeklyTimetable>> Function(String yearId)
    timetable,
    required Future<Set<String>> Function() closedDays,
    required CurrentUserContext currentUser,
    required String Function() newId,
    SyncEngine? syncEngine,
    Clock now = systemClock,
  }) : _reader = reader,
       _dao = dao,
       _resources = resources,
       _timetable = timetable,
       _closedDays = closedDays,
       _currentUser = currentUser,
       _newId = newId,
       _syncEngine = syncEngine,
       _now = now;

  @override
  Future<Either<Failure, TeacherCourses>> load() => _guard(() async {
    final now = DateTime.fromMillisecondsSinceEpoch(_now(), isUtc: true);
    final read = await _reader.read(today: SchoolTime.today(now));
    if (read.courses.isEmpty) return read;
    final next = await _nextSessions(read, SchoolTime.wallClock(now));
    return TeacherCourses(
      courses: [
        for (final c in read.courses)
          c.withNext({
            for (final room in c.programme.classes)
              room.id: ?next[(c.id, room.id)],
          }),
      ],
    );
  });

  /// Sans emploi du temps lisible, l'écran se passe de la prochaine séance.
  Future<Map<(String, String), NextSession>> _nextSessions(
    TeacherCourses read,
    DateTime now,
  ) async {
    try {
      final year = read.courses.first.yearId;
      final timetable = (await _timetable(year)).fold((_) => null, (t) => t);
      if (timetable == null) return const {};
      final closed = await _closedDays();
      return {
        for (final c in read.courses)
          for (final e in NextSessions.of(
            rows: timetable.rows,
            courses: {for (final x in c.courses) x.coursId: x.classroomId},
            now: now,
            closedDays: closed,
          ).entries)
            (c.id, e.key): e.value,
      };
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<Either<Failure, SavedChapter>> saveChapter(
    TeacherCourse course,
    TeacherChapterDraft draft,
  ) => _guard(() async {
    final id = draft.id ?? _newId();
    final classChapters = await _dao.save(
      draft,
      id: id,
      programmeId: course.id,
      coursIds: [
        for (final c in course.courses)
          if (c.branchId == draft.branchId) c.coursId,
      ],
      newId: _newId,
      writer: (uid: _currentUser.uid, schoolId: _currentUser.schoolId),
      nowMs: _now(),
    );
    // Une ressource se joint par une classe ; le serveur la montre à toutes.
    var kept = true;
    if (classChapters.entries.firstOrNull case final first?) {
      final chapter = Chapitre(
        id: first.value,
        coursId: first.key,
        ordre: 0,
        titre: draft.title,
      );
      for (final r in draft.resources) {
        kept = (await _resources.addRessource(chapter, r)).isRight() && kept;
      }
    }
    if (_syncEngine case final engine?) unawaited(engine.flush());
    return (id: id, resourcesKept: kept);
  });

  @override
  Future<Either<Failure, TeacherChapterDraft>> draftOf(
    TeacherCourse course,
    String chapterId,
  ) async {
    final read = await _guard(
      () => _dao.draftOf(chapterId, uid: _currentUser.uid),
    );
    return read.flatMap(
      (draft) => draft == null
          ? const Left(NotFoundFailure('Chapitre introuvable'))
          : Right(draft),
    );
  }

  @override
  Future<Either<Failure, Unit>> discardChapter(String chapterId) =>
      _guard(() async {
        await _dao.discard(chapterId, uid: _currentUser.uid);
        return unit;
      });

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }
}
