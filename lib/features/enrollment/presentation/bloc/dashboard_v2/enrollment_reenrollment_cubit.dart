import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';

class EnrollmentReenrollmentState extends Equatable {
  /// `null` avant la lecture, ou quand l'école n'a pas de réinscription à
  /// suivre ([loaded] vrai).
  final ReenrollmentOverview? overview;
  final bool loaded;
  final Failure? failure;

  /// La liste « À relancer » : sa demande, sa page, son échec.
  final PendingReenrollmentQuery? pendingQuery;
  final PendingReenrollmentPage? pending;
  final bool pendingLoading;
  final Failure? pendingFailure;

  const EnrollmentReenrollmentState({
    this.overview,
    this.loaded = false,
    this.failure,
    this.pendingQuery,
    this.pending,
    this.pendingLoading = false,
    this.pendingFailure,
  });

  /// La classe de l'an dernier qui filtre la liste (I9).
  String? get classFilter => pendingQuery?.previousClassroomId;

  @override
  List<Object?> get props => [
    overview,
    loaded,
    failure,
    pendingQuery,
    pending,
    pendingLoading,
    pendingFailure,
  ];
}

/// F · Réinscription (§5) : le haut se lit d'un appel, la liste « À
/// relancer » à part, 10 par page, filtrable par classe (I9). Seule la
/// dernière demande de liste émet.
class EnrollmentReenrollmentCubit extends Cubit<EnrollmentReenrollmentState> {
  final EnrollmentDashboardRepository _repository;
  int _ticket = 0;

  EnrollmentReenrollmentCubit(this._repository)
    : super(const EnrollmentReenrollmentState());

  Future<void> load({bool force = false}) async {
    if (!force && state.loaded && state.failure == null) return;
    final result = await _repository.reenrollment();
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(
        EnrollmentReenrollmentState(
          overview: state.overview,
          loaded: state.loaded,
          failure: failure,
          pendingQuery: state.pendingQuery,
          pending: state.pending,
        ),
      ),
      (overview) async {
        emit(
          EnrollmentReenrollmentState(
            overview: overview,
            loaded: true,
            pendingQuery: state.pendingQuery,
            pending: state.pending,
          ),
        );
        if (overview == null) return;
        final previous = state.pendingQuery;
        await _pending(
          PendingReenrollmentQuery(
            deadlinePassed: overview.deadlinePassed,
            previousClassroomId: previous?.previousClassroomId,
            page: force ? (previous?.page ?? 0) : 0,
          ),
        );
      },
    );
  }

  /// Toucher une classe filtre la liste ; la retoucher retire le filtre.
  Future<void> toggleClass(String? previousClassroomId) {
    final overview = state.overview;
    if (overview == null) return Future.value();
    final same = state.classFilter == previousClassroomId;
    return _pending(
      PendingReenrollmentQuery(
        deadlinePassed: overview.deadlinePassed,
        previousClassroomId: same ? null : previousClassroomId,
      ),
    );
  }

  Future<void> goToPage(int page) {
    final query = state.pendingQuery;
    if (query == null) return Future.value();
    return _pending(
      PendingReenrollmentQuery(
        deadlinePassed: query.deadlinePassed,
        previousClassroomId: query.previousClassroomId,
        page: page,
      ),
    );
  }

  Future<void> retryPending() {
    final query = state.pendingQuery;
    return query == null ? Future.value() : _pending(query);
  }

  Future<void> _pending(PendingReenrollmentQuery query) async {
    final ticket = ++_ticket;
    emit(_with(query: query, page: state.pending, loading: true));
    final result = await _repository.pendingReenrollment(query);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => _with(query: query, page: state.pending, failure: failure),
        (page) => _with(query: query, page: page),
      ),
    );
  }

  EnrollmentReenrollmentState _with({
    required PendingReenrollmentQuery query,
    PendingReenrollmentPage? page,
    bool loading = false,
    Failure? failure,
  }) => EnrollmentReenrollmentState(
    overview: state.overview,
    loaded: state.loaded,
    failure: state.failure,
    pendingQuery: query,
    pending: page,
    pendingLoading: loading,
    pendingFailure: failure,
  );
}
