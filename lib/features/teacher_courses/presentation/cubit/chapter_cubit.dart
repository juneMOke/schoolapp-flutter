import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_ressource.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';

class ChapterState extends Equatable {
  /// Nul : pas encore lu, ou [failure].
  final OpenChapter? open;
  final Failure? failure;

  const ChapterState({this.open, this.failure});

  /// Le chapitre n'est pas, ou plus, sur la tablette.
  bool get gone => open == null && failure is NotFoundFailure;

  @override
  List<Object?> get props => [open, failure];
}

/// Un chapitre ouvert : lu et écrit sur la tablette, réseau ou pas. Chaque
/// geste le relit.
class ChapterCubit extends Cubit<ChapterState> {
  final TeacherCoursesRepository _repository;
  final ChapitreChildrenRepository _children;
  final ResourceSyncSignals _source;
  final DateTime Function() _clock;
  final String courseId;
  final String chapterId;
  final String Function() newId;

  void Function()? _unwatch;
  int _seq = 0;
  bool _deleted = false;

  ChapterCubit({
    required TeacherCoursesRepository repository,
    required ChapitreChildrenRepository children,
    required ResourceSyncSignals source,
    required this.courseId,
    required this.chapterId,
    required this.newId,
    DateTime Function() clock = DateTime.now,
  }) : _repository = repository,
       _children = children,
       _source = source,
       _clock = clock,
       super(const ChapterState());

  DateTime get today => SchoolTime.today(_clock());

  Future<void> load() async {
    _unwatch ??= _source.watch(() => unawaited(_read()));
    await _read();
  }

  Future<void> refresh() async {
    await _source.pull();
    await load();
  }

  /// Une lecture ratée ne remplace pas ce qui est affiché ; un chapitre
  /// retiré, si.
  Future<void> _read() async {
    final seq = ++_seq;
    final result = await _repository.chapter(courseId, chapterId);
    if (seq != _seq || isClosed || _deleted) return;
    result.fold((failure) {
      if (state.open == null || failure is NotFoundFailure) {
        emit(ChapterState(failure: failure));
      }
    }, (open) => emit(ChapterState(open: open)));
  }

  Future<Failure?> _after(Future<Either<Failure, Unit>> write) async {
    final result = await write;
    await _read();
    return result.fold((f) => f, (_) => null);
  }

  /// Un geste n'existe que sur un chapitre lu.
  Future<Failure?> _on(
    Future<Either<Failure, Unit>> Function(OpenChapter open) write,
  ) async {
    final open = state.open;
    return open == null
        ? const NotFoundFailure('Chapitre introuvable')
        : _after(write(open));
  }

  Future<Failure?> mark(
    String lessonId,
    Set<String> classroomIds, {
    String? reason,
  }) => _on(
    (open) => _repository.markLesson(
      open,
      lessonId,
      classroomIds: classroomIds,
      reason: reason,
    ),
  );

  Future<Failure?> setGoal(
    String goalId,
    String classroomId, {
    required bool reached,
  }) => _on(
    (open) => _repository.setGoal(
      open,
      goalId,
      classroomId: classroomId,
      reached: reached,
    ),
  );

  Future<Failure?> saveContent(String lessonId, List<LessonBlock> blocks) =>
      _on((open) => _repository.saveContent(open, lessonId, blocks));

  Future<Either<Failure, SavedChapter>> save(
    OpenChapter open,
    TeacherChapterDraft draft,
  ) => _repository.saveChapter(open.course, draft);

  Future<Failure?> delete() async {
    final result = await _repository.deleteChapter(chapterId);
    return result.fold((f) => f, (_) {
      _deleted = true;
      return null;
    });
  }

  /// Une note se garde sur un chapitre de classe ; elle se lit dans toutes.
  Future<Failure?> addNote(String text) => _on((open) async {
    final copy = open.course.classChapters[chapterId]?.entries.firstOrNull;
    if (copy == null) {
      return const Left(NotFoundFailure('Aucune classe ne suit ce chapitre'));
    }
    return _children.addNote(
      Chapitre(
        id: copy.value,
        coursId: copy.key,
        ordre: 0,
        titre: open.chapter.title,
      ),
      text,
    );
  });

  Future<Failure?> deleteNote(String noteId) =>
      _after(_children.deleteNote(noteId));

  Future<Either<Failure, Uint8List>> openDocument(ChapitreRessource r) =>
      _children.openDocument(r);

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
