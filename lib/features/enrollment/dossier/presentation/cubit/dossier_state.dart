import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';

enum DossierPhase { loading, loaded, error }

/// L'état de l'écran (Q4) : la lecture est locale, donc presque instantanée ;
/// les fantômes ne paraissent que si elle dure ([skeleton]).
class DossierState extends Equatable {
  final DossierPhase phase;
  final DossierView? view;
  final Failure? failure;

  /// Le chargement dure : montrer les fantômes.
  final bool skeleton;

  const DossierState({
    this.phase = DossierPhase.loading,
    this.view,
    this.failure,
    this.skeleton = false,
  });

  DossierState copyWith({
    DossierPhase? phase,
    DossierView? view,
    Failure? failure,
    bool? skeleton,
  }) => DossierState(
    phase: phase ?? this.phase,
    view: view ?? this.view,
    failure: failure,
    skeleton: skeleton ?? this.skeleton,
  );

  @override
  List<Object?> get props => [phase, view, failure, skeleton];
}
