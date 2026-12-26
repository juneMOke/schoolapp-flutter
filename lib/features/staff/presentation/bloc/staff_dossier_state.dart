import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';

/// Ce qu'un geste sur une pièce a donné.
enum StaffDocumentOutcome { saved, retried, saveFailed, openFailed }

/// Le dossier d'un agent, et l'issue du dernier geste.
class StaffDossierState extends Equatable {
  final StaffDossierSnapshot dossier;

  /// Une première lecture a abouti : avant, un dossier vide ne veut rien dire.
  final bool loaded;

  /// Un versement ou une ouverture est en cours : les boutons se taisent.
  final bool busy;

  /// L'issue du dernier geste et son rang : deux issues identiques de suite
  /// s'annoncent chacune.
  final StaffDocumentOutcome? outcome;
  final int outcomeSeq;

  /// La pièce dont parle cette issue.
  final String? outcomeCode;
  final Failure? failure;

  /// Les pièces prises pendant une création, par code : elles attendent que
  /// la fiche existe pour être versées.
  final Map<String, CapturedDocument> held;

  const StaffDossierState({
    this.dossier = StaffDossierSnapshot.empty,
    this.loaded = false,
    this.busy = false,
    this.outcome,
    this.outcomeSeq = 0,
    this.outcomeCode,
    this.failure,
    this.held = const {},
  });

  StaffDossierState copyWith({
    StaffDossierSnapshot? dossier,
    bool? loaded,
    bool? busy,
    StaffDocumentOutcome? outcome,
    String? outcomeCode,
    Failure? failure,
    Map<String, CapturedDocument>? held,
  }) => StaffDossierState(
    dossier: dossier ?? this.dossier,
    loaded: loaded ?? this.loaded,
    busy: busy ?? this.busy,
    outcome: outcome ?? this.outcome,
    outcomeSeq: outcome == null ? outcomeSeq : outcomeSeq + 1,
    outcomeCode: outcome == null ? this.outcomeCode : outcomeCode,
    failure: outcome == null ? this.failure : failure,
    held: held ?? this.held,
  );

  @override
  List<Object?> get props => [
    dossier,
    loaded,
    busy,
    outcome,
    outcomeSeq,
    outcomeCode,
    failure,
    held,
  ];
}
