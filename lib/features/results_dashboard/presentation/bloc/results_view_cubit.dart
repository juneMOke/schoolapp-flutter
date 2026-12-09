import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_dashboard_address.dart';

/// La vue ouverte sur la page : le tableau de bord, ou son palmarès.
class ResultsViewState extends Equatable {
  final bool palmares;

  /// La période close du palmarès ; `null` : la dernière close, choisie par
  /// l'écran quand la frise est connue.
  final String? cibleKey;
  final ResultsPalmaresMode mode;
  final String? classroomId;

  const ResultsViewState({
    this.palmares = false,
    this.cibleKey,
    this.mode = ResultsPalmaresMode.classroom,
    this.classroomId,
  });

  @override
  List<Object?> get props => [palmares, cibleKey, mode, classroomId];
}

/// Tient la vue (tableau de bord / palmarès) pour l'adresse et pour l'écran :
/// un F5 sur le palmarès le rouvre.
class ResultsViewCubit extends Cubit<ResultsViewState> {
  ResultsViewCubit() : super(const ResultsViewState());

  void apply(ResultsDashboardAddress address) => emit(
    ResultsViewState(
      palmares: address.palmares,
      cibleKey: address.palmaresCible,
      mode: address.palmaresMode,
      classroomId: address.palmaresClassroomId,
    ),
  );

  void openPalmares(String? cibleKey) =>
      emit(ResultsViewState(palmares: true, cibleKey: cibleKey));

  void closePalmares() => emit(const ResultsViewState());

  void pickCible(String cibleKey) => emit(
    ResultsViewState(
      palmares: true,
      cibleKey: cibleKey,
      mode: state.mode,
      classroomId: state.classroomId,
    ),
  );

  void pickMode(ResultsPalmaresMode mode) => emit(
    ResultsViewState(
      palmares: true,
      cibleKey: state.cibleKey,
      mode: mode,
      classroomId: state.classroomId,
    ),
  );

  void pickClassroom(String classroomId) => emit(
    ResultsViewState(
      palmares: true,
      cibleKey: state.cibleKey,
      mode: ResultsPalmaresMode.classroom,
      classroomId: classroomId,
    ),
  );
}
