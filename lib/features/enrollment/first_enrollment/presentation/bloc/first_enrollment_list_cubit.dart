import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_projector.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/usecases/load_first_enrollment_use_case.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';

/// La liste Première inscription : lit l'année sur la tablette, puis projette
/// chaque requête en mémoire (contrat §1). La requête vient de l'adresse (Q2).
class FirstEnrollmentListCubit extends Cubit<FirstEnrollmentListState> {
  final LoadFirstEnrollmentUseCase _load;
  final DateTime Function() _schoolToday;
  StreamSubscription<Set<String>>? _pulls;
  String? _yearId;

  /// Les flux que la liste lit (noms logiques des handlers de pull).
  static const Set<String> watched = {
    'enrollment_snapshots',
    'enrollments',
    'enrollment_suspensions',
    'student_documents',
    'student_photos',
  };

  /// [pulls] : les flux qui viennent d'écrire sur la tablette. Une première
  /// copie enchaîne des dizaines de flux ; attendre sa fin laisserait « Aucun
  /// élève » à l'écran alors que les inscriptions sont déjà là.
  FirstEnrollmentListCubit(
    this._load, {
    required DateTime Function() schoolToday,
    Stream<Set<String>>? pulls,
  }) : _schoolToday = schoolToday,
       super(const FirstEnrollmentListState()) {
    _pulls = pulls
        ?.where((resources) => resources.any(watched.contains))
        .listen((_) => unawaited(refresh()));
  }

  @override
  Future<void> close() async {
    await _pulls?.cancel();
    return super.close();
  }

  /// Lit (ou relit, I15) l'année [academicYearId] en gardant la requête.
  /// [beforeSwap] reçoit la page à venir avant qu'elle ne remplace celle
  /// affichée : les lignes qui en sortent glissent d'abord (§6.2, Q12).
  Future<void> load(
    String academicYearId, {
    Future<void> Function(FirstEnrollmentViewData next)? beforeSwap,
  }) async {
    if (isClosed) return;
    _yearId = academicYearId;
    emit(state.copyWith(status: FirstEnrollmentLoadStatus.loading));
    final result = await _load(academicYearId);
    if (isClosed || _yearId != academicYearId) return;
    final snapshot = result.fold((_) => null, (s) => s);
    if (snapshot == null) {
      emit(state.copyWith(status: FirstEnrollmentLoadStatus.failure));
      return;
    }
    final query = state.query;
    var view = _project(snapshot.rows, snapshot.formerSource, query);
    if (beforeSwap != null && state.view != null) {
      await beforeSwap(view);
      if (isClosed || _yearId != academicYearId) return;
      // Une autre question a pu être posée pendant la sortie des lignes.
      if (state.query != query) {
        view = _project(snapshot.rows, snapshot.formerSource, state.query);
      }
    }
    emit(
      state.copyWith(
        status: FirstEnrollmentLoadStatus.ready,
        snapshot: snapshot,
        view: view,
      ),
    );
  }

  Future<void> refresh({
    Future<void> Function(FirstEnrollmentViewData next)? beforeSwap,
  }) async {
    final year = _yearId;
    if (year != null) await load(year, beforeSwap: beforeSwap);
  }

  /// Applique une requête (adresse, liste, critère, tri, vue, page) sans
  /// relire la base.
  void apply(FirstEnrollmentQuery query) {
    final snapshot = state.snapshot;
    if (query == state.query && state.view != null) return;
    emit(
      state.copyWith(
        query: query,
        view: snapshot == null
            ? null
            : _project(snapshot.rows, snapshot.formerSource, query),
      ),
    );
  }

  FirstEnrollmentViewData _project(
    List<FirstEnrollmentRow> rows,
    String? source,
    FirstEnrollmentQuery query,
  ) => FirstEnrollmentProjector.project(
    rows,
    query,
    formerSource: source,
    today: _schoolToday(),
  );
}
