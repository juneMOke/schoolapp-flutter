import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

enum BulletinsCibleStatus { idle, loading, ready, failure }

/// La question posée pour une case : la classe, sa case, l'année.
typedef BulletinsCibleQuestion = ({
  String academicYearId,
  String classroomId,
  BulletinUnite unite,
});

/// Ce que l'écran montre d'une case en plus des bulletins scellés : les
/// résultats de la classe sur la cible (ordre du palmarès, mentions, places
/// provisoires) et, tant qu'elle n'est pas scellée, « Avant de sceller ».
class BulletinsCibleState extends Equatable {
  final BulletinsCibleQuestion? question;
  final BulletinsCibleStatus resultsStatus;
  final ClassResults? results;
  final BulletinsCibleStatus prepStatus;
  final BulletinsPreparation? preparation;
  final ResultatsErrorType prepError;
  final ResultatsErrorType resultsError;

  /// 422 `NO_COURSE` : le barème de la classe ne compte aucun cours. Un refus
  /// métier, pas une panne : réessayer n'y changerait rien.
  final bool noCourse;

  const BulletinsCibleState({
    this.question,
    this.resultsStatus = BulletinsCibleStatus.idle,
    this.results,
    this.prepStatus = BulletinsCibleStatus.idle,
    this.preparation,
    this.prepError = ResultatsErrorType.none,
    this.resultsError = ResultatsErrorType.none,
    this.noCourse = false,
  });

  /// La mention et le nom d'un élève, par son id.
  ClassResultsStudent? student(String? studentId) => results?.eleves
      .where((e) => e.identite.studentId == studentId)
      .firstOrNull;

  @override
  List<Object?> get props => [
    question?.classroomId,
    question?.unite,
    resultsStatus,
    results,
    prepStatus,
    preparation,
    prepError,
    resultsError,
    noCourse,
  ];
}

/// Charge, pour la case choisie, les résultats de la classe (la même lecture
/// que Résultats par classe, copie datée hors ligne comprise) et, si la case
/// n'est pas scellée, ce qui manque avant de la sceller (en ligne).
class BulletinsCibleCubit extends Cubit<BulletinsCibleState> {
  static const noCourseCode = 'NO_COURSE';

  final BulletinsRepository _bulletins;
  final ClassResultsRepository _results;

  BulletinsCibleCubit(this._bulletins, this._results)
    : super(const BulletinsCibleState());

  Future<void> load(BulletinsCibleQuestion question) async {
    final unite = question.unite;
    // Une étape scellée en partie se prépare aussi : ses élèves manquants se
    // scellent par une reprise.
    final prepare =
        unite.etat != BulletinUniteEtat.aVenir &&
        unite.scellement != Scellement.complet;
    final same =
        state.question?.classroomId == question.classroomId &&
        state.question?.unite.id == unite.id;
    emit(
      BulletinsCibleState(
        question: question,
        resultsStatus: BulletinsCibleStatus.loading,
        // Une relecture de la même case garde ce qui est à l'écran.
        results: same ? state.results : null,
        prepStatus: prepare
            ? BulletinsCibleStatus.loading
            : BulletinsCibleStatus.idle,
        preparation: same && prepare ? state.preparation : null,
      ),
    );
    await Future.wait([
      _loadResults(question),
      if (prepare) _loadPreparation(question),
    ]);
  }

  Future<void> reload() async {
    final question = state.question;
    if (question != null) await load(question);
  }

  void reset() => emit(const BulletinsCibleState());

  bool _current(BulletinsCibleQuestion question) =>
      !isClosed &&
      state.question?.classroomId == question.classroomId &&
      state.question?.unite.id == question.unite.id;

  Future<void> _loadResults(BulletinsCibleQuestion question) async {
    final result = await _results.classResults(
      academicYearId: question.academicYearId,
      classroomId: question.classroomId,
      cibleKey: question.unite.cibleKey,
    );
    if (!_current(question)) return;
    result.fold(
      (failure) => emit(
        _copy(
          resultsStatus: BulletinsCibleStatus.failure,
          results: state.results,
          resultsError: palmaresErrorType(failure),
          noCourse:
              failure is ApiValidationFailure &&
              failure.detailCode == noCourseCode,
        ),
      ),
      (results) => emit(
        _copy(resultsStatus: BulletinsCibleStatus.ready, results: results),
      ),
    );
  }

  Future<void> _loadPreparation(BulletinsCibleQuestion question) async {
    final result = await _bulletins.preparation(
      question.unite.cibleDe(question.classroomId),
    );
    if (!_current(question)) return;
    result.fold(
      (failure) => emit(
        _copy(
          prepStatus: BulletinsCibleStatus.failure,
          preparation: null,
          prepError: palmaresErrorType(failure),
        ),
      ),
      (preparation) => emit(
        _copy(
          prepStatus: BulletinsCibleStatus.ready,
          preparation: preparation,
          prepError: ResultatsErrorType.none,
        ),
      ),
    );
  }

  BulletinsCibleState _copy({
    BulletinsCibleStatus? resultsStatus,
    ClassResults? results,
    BulletinsCibleStatus? prepStatus,
    BulletinsPreparation? preparation,
    ResultatsErrorType? prepError,
    ResultatsErrorType? resultsError,
    bool? noCourse,
  }) => BulletinsCibleState(
    question: state.question,
    resultsStatus: resultsStatus ?? state.resultsStatus,
    results: resultsStatus == null ? state.results : results,
    prepStatus: prepStatus ?? state.prepStatus,
    preparation: prepStatus == null ? state.preparation : preparation,
    prepError: prepError ?? state.prepError,
    resultsError: resultsError ?? state.resultsError,
    noCourse: noCourse ?? (resultsStatus == null && state.noCourse),
  );
}
