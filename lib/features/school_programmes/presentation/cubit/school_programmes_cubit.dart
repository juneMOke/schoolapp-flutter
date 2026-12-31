import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';

part 'school_programmes_state.dart';

/// Orga pédagogique ▸ Programmes : un niveau, puis un programme. Tout vient du
/// serveur ; seule la dernière réponse demandée s'affiche.
class SchoolProgrammesCubit extends Cubit<SchoolProgrammesState> {
  final SchoolProgrammesRepository _repository;
  final Future<String?> Function() _academicYearId;
  final DateTime Function() _schoolToday;

  int _overviewSeq = 0;
  int _detailSeq = 0;
  int _untreatedSeq = 0;
  int _flashes = 0;

  SchoolProgrammesCubit({
    required SchoolProgrammesRepository repository,
    required Future<String?> Function() academicYearId,
    required DateTime Function() schoolToday,
  }) : _repository = repository,
       _academicYearId = academicYearId,
       _schoolToday = schoolToday,
       super(const SchoolProgrammesState());

  DateTime get today => _schoolToday();

  void _set(SchoolProgrammesState next) {
    if (!isClosed) emit(next);
  }

  /// Relit tout ce qui est à l'écran.
  Future<void> load() => Future.wait([
    _loadOverview(),
    if (state.programmeId != null) _loadDetail(),
    if (state.view == ProgrammesView.untreated) _loadUntreated(),
  ]);

  /// [quiet] : après un geste, l'écran garde ce qu'il montre.
  Future<void> _loadOverview({bool quiet = false}) async {
    final seq = ++_overviewSeq;
    if (!quiet && state.load == ProgrammesLoad.failure) {
      _set(state.copyWith(load: ProgrammesLoad.loading, failure: () => null));
    }
    final year = await _academicYearId();
    if (seq != _overviewSeq) return;
    final result = year == null
        ? const Left<Failure, ProgrammesOverview>(StorageFailure())
        : await _repository.overview(
            academicYearId: year,
            levelId: state.levelId,
          );
    if (seq != _overviewSeq) return;
    result.fold(
      (failure) {
        if (quiet) return;
        _set(
          state.copyWith(load: ProgrammesLoad.failure, failure: () => failure),
        );
      },
      (overview) => _set(
        state.copyWith(
          load: ProgrammesLoad.ready,
          failure: () => null,
          overview: overview,
        ),
      ),
    );
  }

  Future<void> _loadDetail() async {
    final id = state.programmeId;
    if (id == null) return;
    final seq = ++_detailSeq;
    if (state.detail?.id != id || state.detailLoad == ProgrammesLoad.failure) {
      _set(
        state.copyWith(
          detail: () => null,
          detailLoad: ProgrammesLoad.loading,
          detailFailure: () => null,
        ),
      );
    }
    final result = await _repository.detail(id);
    if (seq != _detailSeq) return;
    result.fold(
      (failure) => _set(
        state.copyWith(
          detailLoad: ProgrammesLoad.failure,
          detailFailure: () => failure,
          ordering: false,
        ),
      ),
      (detail) => _set(
        state.copyWith(
          detail: () => detail,
          detailLoad: ProgrammesLoad.ready,
          detailFailure: () => null,
          // Un lien vers un ordre que plus rien ne peut changer.
          ordering: state.ordering && detail.canReorder,
        ),
      ),
    );
  }

  Future<void> _loadUntreated() async {
    final seq = ++_untreatedSeq;
    final year = await _academicYearId();
    final level = state.levelId ?? state.overview.level?.id;
    // Le niveau n'est connu qu'après la liste : on attend la sienne.
    if (level == null || year == null) {
      if (state.load == ProgrammesLoad.loading) {
        await stream.firstWhere(
          (s) => s.load != ProgrammesLoad.loading,
          orElse: () => state,
        );
        if (seq == _untreatedSeq && state.overview.level != null) {
          return _loadUntreated();
        }
      }
      return;
    }
    if (state.untreatedLoad == ProgrammesLoad.failure) {
      _set(
        state.copyWith(
          untreatedLoad: ProgrammesLoad.loading,
          untreatedFailure: () => null,
        ),
      );
    }
    final result = await _repository.untreated(
      academicYearId: year,
      levelId: level,
    );
    if (seq != _untreatedSeq) return;
    result.fold(
      (failure) => _set(
        state.copyWith(
          untreatedLoad: ProgrammesLoad.failure,
          untreatedFailure: () => failure,
        ),
      ),
      (lessons) => _set(
        state.copyWith(
          untreatedLoad: ProgrammesLoad.ready,
          untreatedFailure: () => null,
          untreated: lessons,
        ),
      ),
    );
  }

  /// L'adresse a changé, ou s'ouvre.
  void follow({
    String? levelId,
    required ProgrammesView view,
    String? programmeId,
    bool ordering = false,
  }) {
    if (levelId != state.levelId) _enterLevel(levelId);
    showView(view);
    programmeId == null ? closeProgramme() : openProgramme(programmeId);
    order(on: ordering && programmeId != null);
  }

  void showLevel(String levelId) {
    if (levelId == (state.levelId ?? state.overview.level?.id)) return;
    _enterLevel(levelId);
    if (state.view == ProgrammesView.untreated) unawaited(_loadUntreated());
  }

  void _enterLevel(String? levelId) {
    _untreatedSeq++;
    _set(
      state.copyWith(
        levelId: () => levelId,
        load: ProgrammesLoad.loading,
        failure: () => null,
        untreatedLoad: ProgrammesLoad.loading,
        untreatedFailure: () => null,
        untreated: (waiting: const [], seen: const []),
      ),
    );
    unawaited(_loadOverview());
  }

  void showView(ProgrammesView view) {
    if (view == state.view) return;
    _set(state.copyWith(view: view));
    if (view == ProgrammesView.untreated) unawaited(_loadUntreated());
  }

  void openProgramme(String programmeId) {
    if (programmeId == state.programmeId) return;
    _set(state.copyWith(programmeId: () => programmeId, ordering: false));
    unawaited(_loadDetail());
  }

  void closeProgramme() {
    if (state.programmeId == null) return;
    _detailSeq++;
    _set(state.copyWith(programmeId: () => null, ordering: false));
  }

  void order({required bool on}) => _set(state.copyWith(ordering: on));

  /// Le programme d'un aperçu, sans l'ouvrir.
  Future<Either<Failure, ProgrammeDetail>> read(String programmeId) =>
      _repository.detail(programmeId);

  Future<Either<Failure, List<OrderChange>>> changes(String programmeId) =>
      _repository.changes(programmeId);

  Future<Either<Failure, ProgrammeDetail>> saveChapter(
    ProgrammeDetail programme, {
    String? chapterId,
    required ChapterDraft draft,
  }) => _repository.saveChapter(programme, chapterId: chapterId, draft: draft);

  Future<Either<Failure, ProgrammeDetail>> deleteChapter(
    ProgrammeDetail programme,
    String chapterId,
  ) => _repository.deleteChapter(programme, chapterId);

  Future<Either<Failure, ProgrammeDetail>> adoptChapter(
    ProgrammeDetail programme,
    String chapterId,
  ) => _repository.adoptChapter(programme, chapterId);

  Future<Either<Failure, ProgrammeDetail>> saveOrder(
    ProgrammeDetail programme, {
    required List<({String id, String? periodId})> chapters,
    String? message,
  }) => _repository.saveOrder(programme, chapters: chapters, message: message);

  /// Montre le programme rendu par un geste, une fois sa fenêtre refermée.
  void apply(ProgrammeDetail detail, {Set<String> touched = const {}}) {
    // Une lecture partie avant le geste rendrait l'ancien programme.
    _detailSeq++;
    if (state.programmeId == detail.id) {
      _set(
        state.copyWith(
          detail: () => detail,
          detailLoad: ProgrammesLoad.ready,
          detailFailure: () => null,
          ordering: false,
          flash: (id: ++_flashes, keys: touched),
        ),
      );
    }
    unawaited(_loadOverview(quiet: true));
  }

  /// L'écran montrait une version dépassée.
  Future<void> reload() {
    _set(state.copyWith(ordering: false));
    return load();
  }

  /// Rend l'échec, ou nul une fois la leçon rangée.
  Future<Failure?> decide(
    UntreatedLesson lesson,
    UntreatedDecision decision, {
    String? message,
  }) async {
    final result = await _repository.decide(lesson, decision, message: message);
    return result.fold((failure) => failure, (answered) {
      _untreatedSeq++;
      List<UntreatedLesson> others(List<UntreatedLesson> all) => [
        for (final l in all)
          if (l.key != lesson.key) l,
      ];
      _set(
        state.copyWith(
          untreated: (
            waiting: others(state.untreated.waiting),
            seen: [answered, ...others(state.untreated.seen)],
          ),
          flash: (id: ++_flashes, keys: {lesson.key}),
        ),
      );
      unawaited(_loadOverview(quiet: true));
      return null;
    });
  }
}
