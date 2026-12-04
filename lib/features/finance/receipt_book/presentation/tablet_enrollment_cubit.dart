import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

class TabletEnrollmentState extends Equatable {
  final bool loading;
  final bool submitting;
  final TabletEnrollment? enrollment;

  /// Le dernier refus, `null` s'il n'y en a pas.
  final Failure? failure;

  const TabletEnrollmentState({
    this.loading = true,
    this.submitting = false,
    this.enrollment,
    this.failure,
  });

  @override
  List<Object?> get props => [loading, submitting, enrollment, failure];
}

/// L'enregistrement de cette tablette pour le carnet de reçus (audit FAC-01).
class TabletEnrollmentCubit extends Cubit<TabletEnrollmentState> {
  final TabletEnrollmentRepository _repository;
  final Future<void> Function()? _onEnrolled;

  TabletEnrollmentCubit(this._repository, {Future<void> Function()? onEnrolled})
    : _onEnrolled = onEnrolled,
      super(const TabletEnrollmentState());

  Future<void> load() async {
    final enrollment = await _repository.current();
    if (isClosed) return;
    emit(TabletEnrollmentState(loading: false, enrollment: enrollment));
  }

  Future<void> enroll(String label) async {
    if (state.submitting || label.trim().isEmpty) return;
    emit(const TabletEnrollmentState(loading: false, submitting: true));
    final result = await _repository.enroll(label);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(TabletEnrollmentState(loading: false, failure: failure)),
      (enrollment) {
        emit(TabletEnrollmentState(loading: false, enrollment: enrollment));
        // Sans attendre : la page n'a pas à patienter derrière le réseau.
        _onEnrolled?.call();
      },
    );
  }
}
