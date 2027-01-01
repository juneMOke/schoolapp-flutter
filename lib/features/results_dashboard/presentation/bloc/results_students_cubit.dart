import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

enum ResultsStudentsStatus { loading, success, failure }

class ResultsStudentsState extends Equatable {
  final ResultsStudentsStatus status;
  final List<ResultsStudent> eleves;
  final int total;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final String? comparaisonLibelle;
  final Failure? failure;

  const ResultsStudentsState({
    this.status = ResultsStudentsStatus.loading,
    this.eleves = const [],
    this.total = 0,
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.comparaisonLibelle,
    this.failure,
  });

  ResultsStudentsState copyWith({
    ResultsStudentsStatus? status,
    List<ResultsStudent>? eleves,
    int? total,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    String? comparaisonLibelle,
    Failure? failure,
  }) => ResultsStudentsState(
    status: status ?? this.status,
    eleves: eleves ?? this.eleves,
    total: total ?? this.total,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    comparaisonLibelle: comparaisonLibelle ?? this.comparaisonLibelle,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    eleves,
    total,
    page,
    hasMore,
    loadingMore,
    comparaisonLibelle,
    failure,
  ];
}

/// La liste d'une modale (tranche, sous le seuil, en baisse), sur la question
/// **de la page** : mêmes paramètres que les chiffres (règle 14).
class ResultsStudentsCubit extends Cubit<ResultsStudentsState> {
  final ResultsDashboardRepository _repository;
  final String _academicYearId;
  final ResultsQuestion _question;
  final ResultsStudentFilter _filter;

  ResultsStudentsCubit({
    required ResultsDashboardRepository repository,
    required String academicYearId,
    required ResultsQuestion question,
    required ResultsStudentFilter filter,
  }) : _repository = repository,
       _academicYearId = academicYearId,
       _question = question,
       _filter = filter,
       super(const ResultsStudentsState());

  ResultsStudentFilter get filter => _filter;

  Future<void> load() async {
    emit(const ResultsStudentsState());
    final result = await (_filter == ResultsStudentFilter.ranked
        ? _fetchRanked()
        : _fetch(0));
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        ResultsStudentsState(
          status: ResultsStudentsStatus.failure,
          failure: failure,
        ),
      ),
      (page) => emit(
        ResultsStudentsState(
          status: ResultsStudentsStatus.success,
          eleves: page.eleves,
          total: page.total,
          hasMore: page.hasMore,
          comparaisonLibelle: page.comparaisonLibelle,
        ),
      ),
    );
  }

  /// La page suivante, ajoutée sous la liste. Un échec la laisse telle quelle.
  Future<void> more() async {
    if (!state.hasMore || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true));
    final next = state.page + 1;
    final result = await _fetch(next);
    if (isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(loadingMore: false)),
      (page) => emit(
        state.copyWith(
          eleves: [...state.eleves, ...page.eleves],
          page: next,
          total: page.total,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      ),
    );
  }

  /// Une classe tient en quelques pages : on les lit toutes, puis on range
  /// par place.
  Future<Either<Failure, ResultsStudentsPage>> _fetchRanked() async {
    final students = <ResultsStudent>[];
    for (final part in ResultsStudentFilter.rankedParts) {
      var page = 0;
      var more = true;
      while (more) {
        final result = await _fetch(page, part);
        Failure? failure;
        result.fold((f) => failure = f, (value) {
          students.addAll(value.eleves);
          more = value.hasMore && value.eleves.isNotEmpty;
          page++;
        });
        if (failure case final f?) return Left(f);
      }
    }
    students.sort(
      (a, b) => (a.place ?? students.length + 1).compareTo(
        b.place ?? students.length + 1,
      ),
    );
    return Right(
      ResultsStudentsPage(
        total: students.length,
        page: 0,
        size: students.length,
        eleves: students,
      ),
    );
  }

  Future<Either<Failure, ResultsStudentsPage>> _fetch(
    int page, [
    ResultsStudentFilter? filter,
  ]) => _repository.students(
    _academicYearId,
    _question,
    filter ?? _filter,
    page: page,
    size: AppConstants.resultsDashboardStudentsPageSize,
  );
}
