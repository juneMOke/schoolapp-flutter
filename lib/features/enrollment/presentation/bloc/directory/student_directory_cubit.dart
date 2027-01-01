import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';

enum StudentDirectoryStatus { initial, loading, success, failure }

class StudentDirectoryState extends Equatable {
  final StudentDirectoryStatus status;
  final StudentDirectoryQuery query;
  final StudentDirectoryPage? page;
  final Failure? failure;

  const StudentDirectoryState({
    this.status = StudentDirectoryStatus.initial,
    this.query = const StudentDirectoryQuery(),
    this.page,
    this.failure,
  });

  StudentDirectoryState copyWith({
    StudentDirectoryStatus? status,
    StudentDirectoryQuery? query,
    StudentDirectoryPage? page,
    Failure? failure,
  }) => StudentDirectoryState(
    status: status ?? this.status,
    query: query ?? this.query,
    page: page ?? this.page,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, query, page, failure];
}

/// La liste nominative du tableau de bord (R29) : chaque changement de
/// filtre ou de fenêtre revient en page 1 (I19). Seule la dernière requête
/// émet : une réponse lente d'un filtre abandonné n'écrase pas la suivante.
class StudentDirectoryCubit extends Cubit<StudentDirectoryState> {
  final EnrollmentDirectoryRepository _repository;
  int _generation = 0;

  StudentDirectoryCubit(this._repository)
    : super(const StudentDirectoryState());

  Future<void> load(StudentDirectoryQuery query) async {
    final generation = ++_generation;
    // Un autre filtre : les lignes de l'ancien ne restent pas cliquables
    // pendant la lecture. Une autre page du même filtre les garde.
    final sameFilter = query.copyWith(page: 0) == state.query.copyWith(page: 0);
    emit(
      sameFilter
          ? state.copyWith(status: StudentDirectoryStatus.loading, query: query)
          : StudentDirectoryState(
              status: StudentDirectoryStatus.loading,
              query: query,
            ),
    );
    final result = await _repository.students(query);
    if (isClosed || generation != _generation) return;
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: StudentDirectoryStatus.failure,
          failure: failure,
        ),
      ),
      (page) async {
        // Une page devenue hors bornes (la liste a rétréci entre deux
        // lectures) : on relit la dernière page qui existe.
        if (page.totalPages > 0 && query.page >= page.totalPages) {
          return load(query.copyWith(page: page.totalPages - 1));
        }
        emit(
          state.copyWith(status: StudentDirectoryStatus.success, page: page),
        );
      },
    );
  }

  /// Un filtre a changé : retour en page 1.
  Future<void> refine(
    StudentDirectoryQuery Function(StudentDirectoryQuery) f,
  ) => load(f(state.query).copyWith(page: 0));

  Future<void> goToPage(int page) => load(state.query.copyWith(page: page));

  /// La fenêtre du tableau de bord a changé : mêmes filtres, page 1.
  Future<void> setWindow(Map<String, String> window) {
    if (state.status != StudentDirectoryStatus.initial &&
        _sameWindow(window, state.query.window)) {
      return Future.value();
    }
    return load(state.query.copyWith(window: window, page: 0));
  }

  static bool _sameWindow(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  Future<void> retry() => load(state.query);
}
