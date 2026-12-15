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
  int _loadTicket = 0;
  Future<void>? _loading;

  /// La classe que l'adresse demande, retenue jusqu'à la lecture du haut.
  String? _wantedClass;

  EnrollmentReenrollmentCubit(this._repository)
    : super(const EnrollmentReenrollmentState());

  /// Lit le haut de l'onglet. Une lecture déjà en cours sert l'appelant
  /// qui ne force pas ; seule la dernière lecture lancée émet.
  Future<void> load({bool force = false}) {
    if (!force && state.loaded && state.failure == null) return Future.value();
    if (!force && _loading != null) return _loading!;
    final run = _load(force, ++_loadTicket);
    _loading = run;
    return run.whenComplete(() {
      if (identical(_loading, run)) _loading = null;
    });
  }

  Future<void> _load(bool force, int ticket) async {
    final result = await _repository.reenrollment();
    if (isClosed || ticket != _loadTicket) return;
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
            previousClassroomId: _wantedClass,
            page: force ? (previous?.page ?? 0) : 0,
          ),
        );
      },
    );
  }

  /// La classe de l'adresse (I9) : `null` retire le filtre. Le geste
  /// « toucher une classe, la retoucher » se décide dans la page, qui écrit
  /// l'adresse.
  Future<void> selectClass(String? previousClassroomId) {
    _wantedClass = previousClassroomId;
    final overview = state.overview;
    if (overview == null || state.classFilter == previousClassroomId) {
      return Future.value();
    }
    return _pending(
      PendingReenrollmentQuery(
        deadlinePassed: overview.deadlinePassed,
        previousClassroomId: previousClassroomId,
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
    // Une page devenue hors bornes après une relecture : la dernière qui
    // existe.
    final outOfRange = result.fold(
      (_) => null,
      (page) => page.totalPages > 0 && query.page >= page.totalPages
          ? page.totalPages - 1
          : null,
    );
    if (outOfRange != null) {
      return _pending(
        PendingReenrollmentQuery(
          deadlinePassed: query.deadlinePassed,
          previousClassroomId: query.previousClassroomId,
          page: outOfRange,
        ),
      );
    }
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
