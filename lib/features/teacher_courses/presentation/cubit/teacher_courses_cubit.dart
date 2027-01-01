import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';

enum TeacherCoursesLoad { loading, ready, failure }

/// Ce que montre la liste.
enum TeacherCoursesView { all, late }

/// Les parties d'un chapitre ouvert.
enum ChapterPart { lessons, tracking, preparation }

/// Le chapitre que le dernier geste a touché : sa ligne s'éclaire.
typedef ChapterFlash = ({int id, String chapterId});

class TeacherCoursesState extends Equatable {
  final TeacherCoursesLoad load;
  final Failure? failure;
  final TeacherCourses data;
  final TeacherCoursesView view;

  /// Le cours ouvert ; nul, la liste.
  final String? courseId;

  /// La sous-branche montrée ; nulle, toutes.
  final String? branchId;

  /// Le chapitre ouvert dans le cours ; nul, le cours.
  final String? chapterId;
  final ChapterPart part;

  /// La leçon choisie ; nulle, celle où en sont les classes.
  final String? lessonId;
  final ChapterFlash? flash;

  const TeacherCoursesState({
    this.load = TeacherCoursesLoad.loading,
    this.failure,
    this.data = const TeacherCourses(),
    this.view = TeacherCoursesView.all,
    this.courseId,
    this.branchId,
    this.chapterId,
    this.part = ChapterPart.lessons,
    this.lessonId,
    this.flash,
  });

  TeacherCourse? get course =>
      data.courses.where((c) => c.id == courseId).firstOrNull;

  List<TeacherCourse> get shown => switch (view) {
    TeacherCoursesView.all => data.courses,
    TeacherCoursesView.late => data.lateOnes,
  };

  TeacherCoursesState copyWith({
    TeacherCoursesLoad? load,
    Failure? Function()? failure,
    TeacherCourses? data,
    TeacherCoursesView? view,
    String? Function()? courseId,
    String? Function()? branchId,
    String? Function()? chapterId,
    ChapterPart? part,
    String? Function()? lessonId,
    ChapterFlash? flash,
  }) => TeacherCoursesState(
    load: load ?? this.load,
    failure: failure == null ? this.failure : failure(),
    data: data ?? this.data,
    view: view ?? this.view,
    courseId: courseId == null ? this.courseId : courseId(),
    branchId: branchId == null ? this.branchId : branchId(),
    chapterId: chapterId == null ? this.chapterId : chapterId(),
    part: part ?? this.part,
    lessonId: lessonId == null ? this.lessonId : lessonId(),
    flash: flash ?? this.flash,
  );

  @override
  List<Object?> get props => [
    load,
    failure,
    data,
    view,
    courseId,
    branchId,
    chapterId,
    part,
    lessonId,
    flash,
  ];
}

/// Cours ▸ Mes cours : un cours par niveau, pour toutes les classes de
/// l'enseignant. Lu et écrit sur la tablette, réseau ou pas.
class TeacherCoursesCubit extends Cubit<TeacherCoursesState> {
  final TeacherCoursesRepository _repository;
  final ResourceSyncSignals _source;
  final DateTime Function() _clock;

  /// Un identifiant neuf (une ressource à joindre).
  final String Function() newId;

  void Function()? _unwatch;
  int _seq = 0;
  int _flashes = 0;

  TeacherCoursesCubit({
    required TeacherCoursesRepository repository,
    required ResourceSyncSignals source,
    required this.newId,
    DateTime Function() clock = DateTime.now,
  }) : _repository = repository,
       _source = source,
       _clock = clock,
       super(const TeacherCoursesState());

  /// Le jour de l'école.
  DateTime get today => SchoolTime.today(_clock());

  void _set(TeacherCoursesState next) {
    if (!isClosed) emit(next);
  }

  Future<void> load() async {
    if (state.load == TeacherCoursesLoad.failure) {
      _set(state.copyWith(load: TeacherCoursesLoad.loading));
    }
    _unwatch ??= _source.watch(() => unawaited(_read()));
    await _read();
  }

  /// Tire les flux de l'écran ; la fin de la descente le relit.
  Future<void> refresh() async {
    await _source.pull();
    await load();
  }

  /// Un échec ne remplace jamais ce qui est déjà affiché.
  Future<void> _read() async {
    final seq = ++_seq;
    final result = await _repository.load();
    if (seq != _seq) return;
    result.fold(
      (failure) {
        if (state.load == TeacherCoursesLoad.ready) return;
        _set(
          state.copyWith(
            load: TeacherCoursesLoad.failure,
            failure: () => failure,
          ),
        );
      },
      (data) => _set(
        state.copyWith(
          load: TeacherCoursesLoad.ready,
          failure: () => null,
          data: data,
        ),
      ),
    );
  }

  /// L'adresse a changé, ou s'ouvre.
  void follow({
    required TeacherCoursesView view,
    String? courseId,
    String? branchId,
    String? chapterId,
    ChapterPart part = ChapterPart.lessons,
    String? lessonId,
  }) => _set(
    state.copyWith(
      view: view,
      courseId: () => courseId,
      branchId: () => courseId == null ? null : branchId,
      chapterId: () => courseId == null ? null : chapterId,
      part: part,
      lessonId: () => lessonId,
    ),
  );

  void showView(TeacherCoursesView view) => _set(state.copyWith(view: view));

  void openCourse(String courseId) => _set(
    state.copyWith(
      courseId: () => courseId,
      branchId: () => null,
      chapterId: () => null,
    ),
  );

  void closeCourse() => _set(
    state.copyWith(
      courseId: () => null,
      branchId: () => null,
      chapterId: () => null,
    ),
  );

  void openChapter(String courseId, String chapterId) => _set(
    state.copyWith(
      courseId: () => courseId,
      chapterId: () => chapterId,
      part: ChapterPart.lessons,
      lessonId: () => null,
    ),
  );

  /// Le cours se relit : ses leçons faites ou rédigées ont pu changer.
  void closeChapter() {
    _set(state.copyWith(chapterId: () => null));
    unawaited(_read());
  }

  void showPart(ChapterPart part) => _set(state.copyWith(part: part));

  void showLesson(String lessonId) =>
      _set(state.copyWith(lessonId: () => lessonId));

  void showBranch(String? branchId) =>
      _set(state.copyWith(branchId: () => branchId));

  Future<Either<Failure, SavedChapter>> saveChapter(
    TeacherCourse course,
    TeacherChapterDraft draft,
  ) => _repository.saveChapter(course, draft);

  Future<Either<Failure, TeacherChapterDraft>> draftOf(
    TeacherCourse course,
    String chapterId,
  ) => _repository.draftOf(course, chapterId);

  /// Montre le chapitre enregistré, sa fenêtre refermée.
  Future<void> show(String chapterId) async {
    _set(
      state.copyWith(
        branchId: () => null,
        flash: (id: ++_flashes, chapterId: chapterId),
      ),
    );
    await _read();
  }

  Future<Failure?> discard(String chapterId) async {
    final result = await _repository.discardChapter(chapterId);
    await _read();
    return result.fold((f) => f, (_) => null);
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
