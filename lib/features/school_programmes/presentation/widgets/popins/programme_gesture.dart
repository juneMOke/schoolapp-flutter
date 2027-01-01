import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_refusal.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';

/// Ce qu'un geste sur un programme a donné.
sealed class GestureResult {
  const GestureResult();

  factory GestureResult.of(Either<Failure, ProgrammeDetail> result) =>
      result.fold(
        (failure) =>
            failure is NotFoundFailure ||
                (ProgrammeRefusal.of(failure)?.outdated ?? false)
            ? const GestureOutdated()
            : GestureFailed(failure),
        GestureDone.new,
      );
}

class GestureDone extends GestureResult {
  final ProgrammeDetail programme;

  const GestureDone(this.programme);
}

/// Le programme a changé entre-temps : la fenêtre se ferme, l'écran se relit.
class GestureOutdated extends GestureResult {
  const GestureOutdated();
}

/// La fenêtre reste ouverte et dit pourquoi.
class GestureFailed extends GestureResult {
  final Failure failure;

  const GestureFailed(this.failure);
}

/// Les gestes d'un chapitre, branchés sur le serveur.
class ChapterGestures {
  final SchoolProgrammesCubit _cubit;

  const ChapterGestures(this._cubit);

  Future<GestureResult> save(
    ProgrammeDetail programme,
    String? chapterId,
    ChapterDraft draft,
  ) async => GestureResult.of(
    await _cubit.saveChapter(programme, chapterId: chapterId, draft: draft),
  );

  Future<GestureResult> delete(
    ProgrammeDetail programme,
    String chapterId,
  ) async => GestureResult.of(await _cubit.deleteChapter(programme, chapterId));

  Future<GestureResult> adopt(
    ProgrammeDetail programme,
    String chapterId,
  ) async => GestureResult.of(await _cubit.adoptChapter(programme, chapterId));
}
