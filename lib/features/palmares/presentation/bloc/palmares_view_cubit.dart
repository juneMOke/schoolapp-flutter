import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';

/// L'onglet ouvert et la classe de la grille : ce que l'adresse garde en
/// plus de la question.
class PalmaresViewState extends Equatable {
  final PalmaresTab tab;
  final String? gridClassroomId;

  const PalmaresViewState({
    this.tab = PalmaresTab.byClass,
    this.gridClassroomId,
  });

  @override
  List<Object?> get props => [tab, gridClassroomId];
}

class PalmaresViewCubit extends Cubit<PalmaresViewState> {
  PalmaresViewCubit() : super(const PalmaresViewState());

  void apply(PalmaresPageAddress address) => emit(
    PalmaresViewState(
      tab: address.tab,
      gridClassroomId: address.gridClassroomId,
    ),
  );

  void open(PalmaresTab tab) =>
      emit(PalmaresViewState(tab: tab, gridClassroomId: state.gridClassroomId));

  /// « Voir la grille des notes » d'une classe (I9) ou la liste Classe de
  /// l'onglet Grille (I7).
  void showGrid(String classroomId) => emit(
    PalmaresViewState(tab: PalmaresTab.grid, gridClassroomId: classroomId),
  );
}
