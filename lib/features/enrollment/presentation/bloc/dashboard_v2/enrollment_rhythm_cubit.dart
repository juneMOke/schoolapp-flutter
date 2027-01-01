import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';

/// Le rythme (bloc D) : la seule partie soumise à la période (R7, A3).
class EnrollmentRhythmState extends Equatable {
  final RhythmPeriod period;
  final EnrollmentRhythm? rhythm;
  final bool loading;
  final Failure? failure;

  const EnrollmentRhythmState({
    this.period = const RhythmPeriod(RhythmPeriodKind.week),
    this.rhythm,
    this.loading = false,
    this.failure,
  });

  @override
  List<Object?> get props => [period, rhythm, loading, failure];
}

class EnrollmentRhythmCubit extends Cubit<EnrollmentRhythmState> {
  final EnrollmentDashboardRepository _repository;
  int _ticket = 0;

  EnrollmentRhythmCubit(this._repository)
    : super(const EnrollmentRhythmState());

  /// Lit [period] ; sans [force], une période déjà lue ne repart pas.
  Future<void> select(RhythmPeriod period, {bool force = false}) async {
    if (!force &&
        period == state.period &&
        (state.rhythm != null || state.loading)) {
      return;
    }
    final ticket = ++_ticket;
    // Le graphique d'une autre période ne reste pas sous le nouveau titre ;
    // une relecture de la même période garde le sien (F2).
    final keep = period == state.period ? state.rhythm : null;
    emit(EnrollmentRhythmState(period: period, rhythm: keep, loading: true));
    final result = await _repository.rhythm(period);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => EnrollmentRhythmState(
          period: period,
          rhythm: keep,
          failure: failure,
        ),
        (value) => EnrollmentRhythmState(period: period, rhythm: value),
      ),
    );
  }
}
