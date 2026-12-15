import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';

/// La vue d'ensemble (blocs A, B, C) et les brouillons du poste.
///
/// Une relecture garde les derniers chiffres à l'écran (F2) : le squelette ne
/// se montre qu'au premier chargement, et un échec de relecture laisse les
/// chiffres en place avec son erreur à côté.
class EnrollmentOverviewState extends Equatable {
  final EnrollmentOverview? overview;
  final int deviceDrafts;
  final bool loading;
  final Failure? failure;

  const EnrollmentOverviewState({
    this.overview,
    this.deviceDrafts = 0,
    this.loading = false,
    this.failure,
  });

  /// Premier chargement : rien à montrer encore.
  bool get firstLoad => overview == null && loading;

  @override
  List<Object?> get props => [overview, deviceDrafts, loading, failure];
}

class EnrollmentOverviewCubit extends Cubit<EnrollmentOverviewState> {
  final EnrollmentDashboardRepository _repository;
  int _ticket = 0;

  EnrollmentOverviewCubit(this._repository)
    : super(const EnrollmentOverviewState());

  /// Lit la vue d'ensemble de l'année [academicYearId]. Seule la dernière
  /// demande compte : une réponse plus ancienne arrivée après est ignorée.
  Future<void> load(String academicYearId) async {
    final ticket = ++_ticket;
    emit(
      EnrollmentOverviewState(
        overview: state.overview,
        deviceDrafts: state.deviceDrafts,
        loading: true,
      ),
    );
    final results = await (
      _repository.overview(academicYearId),
      _repository.deviceDrafts(academicYearId),
    ).wait;
    if (isClosed || ticket != _ticket) return;
    final (overview, drafts) = results;
    emit(
      overview.fold(
        (failure) => EnrollmentOverviewState(
          overview: state.overview,
          deviceDrafts: drafts,
          failure: failure,
        ),
        (value) =>
            EnrollmentOverviewState(overview: value, deviceDrafts: drafts),
      ),
    );
  }
}
