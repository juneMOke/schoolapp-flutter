import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablets_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

class SchoolTabletsState extends Equatable {
  final bool loading;
  final List<SchoolTablet> tablets;

  /// L'échec du chargement ; la liste n'est alors pas montrée.
  final Failure? failure;

  /// L'id de CETTE tablette, pour la reconnaître dans la liste.
  final String? ownId;

  /// La tablette en cours de révocation.
  final String? revokingId;

  const SchoolTabletsState({
    this.loading = true,
    this.tablets = const [],
    this.failure,
    this.ownId,
    this.revokingId,
  });

  SchoolTabletsState copyWith({
    bool? loading,
    List<SchoolTablet>? tablets,
    Failure? failure,
    String? revokingId,
    bool clearFailure = false,
    bool clearRevoking = false,
  }) => SchoolTabletsState(
    loading: loading ?? this.loading,
    tablets: tablets ?? this.tablets,
    failure: clearFailure ? null : (failure ?? this.failure),
    ownId: ownId,
    revokingId: clearRevoking ? null : (revokingId ?? this.revokingId),
  );

  @override
  List<Object?> get props => [loading, tablets, failure, ownId, revokingId];
}

/// Les tablettes de l'école, et leur révocation par la direction (S1 §1).
class SchoolTabletsCubit extends Cubit<SchoolTabletsState> {
  final SchoolTabletsRepository _repository;
  final TabletEnrollmentRepository _own;

  SchoolTabletsCubit(this._repository, this._own)
    : super(const SchoolTabletsState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    final own = await _own.current();
    final result = await _repository.list();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        SchoolTabletsState(
          loading: false,
          failure: failure,
          ownId: own?.deviceId,
        ),
      ),
      (tablets) => emit(
        SchoolTabletsState(
          loading: false,
          tablets: tablets,
          ownId: own?.deviceId,
        ),
      ),
    );
  }

  /// Révoque [id] ; rend l'échec, `null` si c'est fait. Révoquer CETTE
  /// tablette la fait aussitôt se tenir pour révoquée : plus de signature.
  Future<Failure?> revoke(String id, String reason) async {
    if (state.revokingId != null || reason.trim().isEmpty) return null;
    emit(state.copyWith(revokingId: id));
    final result = await _repository.revoke(id, reason);
    if (isClosed) return null;
    return result.fold(
      (failure) async {
        emit(state.copyWith(clearRevoking: true));
        return failure;
      },
      (revoked) async {
        if (revoked.id == state.ownId) {
          await _own.markRevoked(revoked.revokedAt ?? DateTime.now().toUtc());
        }
        if (isClosed) return null;
        emit(
          state.copyWith(
            clearRevoking: true,
            tablets: [
              for (final t in state.tablets) t.id == revoked.id ? revoked : t,
            ],
          ),
        );
        return null;
      },
    );
  }
}
