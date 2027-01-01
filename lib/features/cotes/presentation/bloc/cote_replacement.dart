import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';

/// Une cote déjà posée vient d'être changée (R8) : ce qu'elle était, ce qu'elle
/// est. [sequence] distingue deux changements identiques de suite.
class CoteReplacement extends Equatable {
  final CoteCell before;
  final CoteCell after;
  final int sequence;

  const CoteReplacement({
    required this.before,
    required this.after,
    required this.sequence,
  });

  CoteCellKey get key => before.key;

  /// Vrai si la case porte encore ce que ce changement y a mis : après une
  /// autre écriture, « Annuler » effacerait plus que lui.
  bool stillIn(CoteCell? cell) =>
      cell != null &&
      cell.ownValue == after.ownValue &&
      cell.ownStatut == after.ownStatut;

  @override
  List<Object?> get props => [before, after, sequence];
}
