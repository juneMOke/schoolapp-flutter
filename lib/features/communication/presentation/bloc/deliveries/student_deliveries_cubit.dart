import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';
import 'package:school_app_flutter/features/communication/domain/repositories/student_delivery_repository.dart';

enum StudentDeliveriesStatus { idle, loading, success, failure }

class StudentDeliveriesState extends Equatable {
  final StudentDeliveriesStatus status;
  final List<StudentDelivery> items;
  final String? nextCursor;

  /// Une page suivante en cours : la liste reste affichée.
  final bool loadingMore;
  final Failure? failure;

  const StudentDeliveriesState({
    this.status = StudentDeliveriesStatus.idle,
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.failure,
  });

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [status, items, nextCursor, loadingMore, failure];
}

/// L'historique des communiqués d'un élève, page par page, en ligne.
class StudentDeliveriesCubit extends Cubit<StudentDeliveriesState> {
  final StudentDeliveryRepository _repository;
  String? _studentId;

  StudentDeliveriesCubit(this._repository)
    : super(const StudentDeliveriesState());

  Future<void> load(String studentId) async {
    _studentId = studentId;
    emit(const StudentDeliveriesState(status: StudentDeliveriesStatus.loading));
    final result = await _repository.page(studentId);
    if (isClosed || _studentId != studentId) return;
    result.fold(
      (failure) => emit(
        StudentDeliveriesState(
          status: StudentDeliveriesStatus.failure,
          failure: failure,
        ),
      ),
      (page) => emit(
        StudentDeliveriesState(
          status: StudentDeliveriesStatus.success,
          items: page.content,
          nextCursor: page.nextCursor,
        ),
      ),
    );
  }

  /// La page suivante ; un échec garde la liste et le curseur, pour réessayer.
  Future<void> more() async {
    final studentId = _studentId;
    final cursor = state.nextCursor;
    if (studentId == null || cursor == null || state.loadingMore) return;
    final shown = state;
    emit(
      StudentDeliveriesState(
        status: shown.status,
        items: shown.items,
        nextCursor: cursor,
        loadingMore: true,
      ),
    );
    final result = await _repository.page(studentId, cursor: cursor);
    if (isClosed || _studentId != studentId) return;
    result.fold(
      (failure) => emit(
        StudentDeliveriesState(
          status: StudentDeliveriesStatus.success,
          items: shown.items,
          nextCursor: cursor,
          failure: failure,
        ),
      ),
      (page) => emit(
        StudentDeliveriesState(
          status: StudentDeliveriesStatus.success,
          items: [...shown.items, ...page.content],
          nextCursor: page.nextCursor,
        ),
      ),
    );
  }

  /// Après un échec : la première page, ou la suivante.
  Future<void> retry() {
    final studentId = _studentId;
    if (studentId == null) return Future.value();
    return state.status == StudentDeliveriesStatus.failure
        ? load(studentId)
        : more();
  }
}
