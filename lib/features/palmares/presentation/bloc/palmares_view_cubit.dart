import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Ce que l'adresse garde en plus de la question : l'onglet et le périmètre
/// des prix. [origin] et [cibleKey] : un lien sans classe, à résoudre quand
/// les classes sont connues.
class PalmaresViewState extends Equatable {
  final PalmaresTab tab;
  final PalmaresPrizeScope prizes;
  final ResultsQuestion? origin;
  final String? cibleKey;

  const PalmaresViewState({
    this.tab = PalmaresTab.proclamation,
    this.prizes = PalmaresPrizeScope.level,
    this.origin,
    this.cibleKey,
  });

  @override
  List<Object?> get props => [tab, prizes, origin, cibleKey];
}

class PalmaresViewCubit extends Cubit<PalmaresViewState> {
  PalmaresViewCubit() : super(const PalmaresViewState());

  void apply(PalmaresPageAddress address) => emit(
    PalmaresViewState(
      tab: address.tab,
      prizes: address.prizes,
      origin: address.origin,
      cibleKey: address.cibleKey,
    ),
  );

  /// Le lien est résolu : la page a sa classe.
  void settle() =>
      emit(PalmaresViewState(tab: state.tab, prizes: state.prizes));

  void open(PalmaresTab tab) =>
      emit(PalmaresViewState(tab: tab, prizes: state.prizes));

  void award(PalmaresPrizeScope prizes) =>
      emit(PalmaresViewState(tab: state.tab, prizes: prizes));
}
