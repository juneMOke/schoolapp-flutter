import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';

enum FirstEnrollmentLoadStatus { initial, loading, ready, failure }

class FirstEnrollmentListState extends Equatable {
  final FirstEnrollmentLoadStatus status;
  final FirstEnrollmentQuery query;

  /// Les lignes de l'année ; gardées pendant une relecture (I15), pour que la
  /// page ne clignote pas.
  final FirstEnrollmentSnapshot? snapshot;
  final FirstEnrollmentViewData? view;

  const FirstEnrollmentListState({
    this.status = FirstEnrollmentLoadStatus.initial,
    this.query = const FirstEnrollmentQuery(),
    this.snapshot,
    this.view,
  });

  /// Premier chargement : les lignes fantômes (§5). Une relecture garde la
  /// page affichée.
  bool get isFirstLoad =>
      status == FirstEnrollmentLoadStatus.loading && snapshot == null;

  FirstEnrollmentListState copyWith({
    FirstEnrollmentLoadStatus? status,
    FirstEnrollmentQuery? query,
    FirstEnrollmentSnapshot? snapshot,
    FirstEnrollmentViewData? view,
  }) => FirstEnrollmentListState(
    status: status ?? this.status,
    query: query ?? this.query,
    snapshot: snapshot ?? this.snapshot,
    view: view ?? this.view,
  );

  @override
  List<Object?> get props => [status, query, snapshot, view];
}
