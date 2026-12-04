import 'package:dartz/dartz.dart';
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

  Future<void> enroll(String label) => _submit(label, _repository.enroll);

  /// Après une révocation, ou un id déjà pris : nouvelle clé, nouveau code.
  Future<void> reenroll(String label) => _submit(label, _repository.reenroll);

  Future<void> _submit(
    String label,
    Future<Either<Failure, TabletEnrollment>> Function(String) call,
  ) async {
    if (state.submitting || label.trim().isEmpty) return;
    emit(
      TabletEnrollmentState(
        loading: false,
        submitting: true,
        enrollment: state.enrollment,
      ),
    );
    final result = await call(label);
    if (isClosed) return;
    await result.fold(
      (failure) async {
        // Un réenregistrement raté a déjà oublié l'ancien : relire l'état.
        final current = await _repository.current();
        if (isClosed) return;
        emit(
          TabletEnrollmentState(
            loading: false,
            enrollment: current,
            failure: failure,
          ),
        );
      },
      (enrollment) async {
        emit(TabletEnrollmentState(loading: false, enrollment: enrollment));
        // Sans attendre : la page n'a pas à patienter derrière le réseau.
        _onEnrolled?.call();
      },
    );
  }
}
