import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';

class DocumentHistoryState extends Equatable {
  final String? academicYearId;
  final ResultDocumentsFilter filter;
  final bool loading;
  final bool loadingMore;

  /// La dernière réponse ; ses chiffres valent pour toute l'année.
  final ResultDocumentsPage? page;

  /// Les lignes lues, toutes pages confondues.
  final List<ResultDocument> items;
  final Failure? failure;

  const DocumentHistoryState({
    this.academicYearId,
    this.filter = const ResultDocumentsFilter(),
    this.loading = false,
    this.loadingMore = false,
    this.page,
    this.items = const [],
    this.failure,
  });

  DocumentHistoryState copyWith({
    bool? loading,
    bool? loadingMore,
    ResultDocumentsPage? page,
    List<ResultDocument>? items,
    Failure? failure,
  }) => DocumentHistoryState(
    academicYearId: academicYearId,
    filter: filter,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    page: page ?? this.page,
    items: items ?? this.items,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    academicYearId,
    filter,
    loading,
    loadingMore,
    page,
    items,
    failure,
  ];
}

/// Les documents déjà générés, et les chiffres du bandeau.
class DocumentHistoryCubit extends Cubit<DocumentHistoryState> {
  static const _size = AppConstants.resultDocumentsPageSize;

  final ResultDocumentsRepository _repository;
  int _ticket = 0;
  int _nextPage = 1;

  DocumentHistoryCubit(this._repository) : super(const DocumentHistoryState());

  Future<void> load(
    String academicYearId, {
    ResultDocumentsFilter? filter,
  }) async {
    final ticket = ++_ticket;
    final asked = filter ?? state.filter;
    final sameYear = state.academicYearId == academicYearId;
    emit(
      DocumentHistoryState(
        academicYearId: academicYearId,
        filter: asked,
        loading: true,
        // Les chiffres du bandeau restent ; les lignes d'un autre filtre,
        // non.
        page: sameYear ? state.page : null,
        items: sameYear && state.filter == asked ? state.items : const [],
      ),
    );
    final result = await _repository.history(
      academicYearId,
      asked,
      page: 0,
      size: _size,
    );
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: failure)),
      (page) {
        _nextPage = 1;
        emit(state.copyWith(loading: false, page: page, items: page.items));
      },
    );
  }

  Future<void> filter(ResultDocumentsFilter filter) {
    final year = state.academicYearId;
    if (year == null || filter == state.filter) return Future.value();
    return load(year, filter: filter);
  }

  Future<void> refresh() {
    final year = state.academicYearId;
    return year == null ? Future.value() : load(year);
  }

  bool get hasMore =>
      state.page != null && _nextPage * _size < state.page!.total;

  Future<void> loadMore() async {
    final year = state.academicYearId;
    if (year == null || state.loading || state.loadingMore || !hasMore) return;
    final ticket = _ticket;
    emit(state.copyWith(loadingMore: true));
    final result = await _repository.history(
      year,
      state.filter,
      page: _nextPage,
      size: _size,
    );
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure)),
      (page) {
        _nextPage++;
        // Un document ajouté entre-temps décale les pages : pas de doublon.
        final known = {for (final d in state.items) d.id};
        emit(
          state.copyWith(
            loadingMore: false,
            page: page,
            items: [
              ...state.items,
              for (final d in page.items)
                if (!known.contains(d.id)) d,
            ],
          ),
        );
      },
    );
  }
}
