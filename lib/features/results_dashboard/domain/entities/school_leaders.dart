import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

class SchoolLeadersGroup extends Equatable {
  final String id;
  final String libelle;
  final String? cycleId;
  final List<ResultsStudent> eleves;

  const SchoolLeadersGroup({
    required this.id,
    required this.libelle,
    this.cycleId,
    this.eleves = const [],
  });

  @override
  List<Object?> get props => [id, libelle, cycleId, eleves];
}

/// « Meilleurs élèves de l'école » (R22) : 10 de l'école, 5 par cycle, 3 par
/// niveau — sur une cible entièrement close.
class SchoolLeaders extends Equatable {
  final String anneeScolaire;
  final String cibleKey;
  final String cibleLibelle;
  final List<ResultsCycleRef> cycles;
  final DateTime? situationAt;
  final List<ResultsStudent> ecole;
  final List<SchoolLeadersGroup> parCycle;
  final List<SchoolLeadersGroup> parNiveau;

  const SchoolLeaders({
    required this.anneeScolaire,
    required this.cibleKey,
    required this.cibleLibelle,
    this.cycles = const [],
    this.situationAt,
    this.ecole = const [],
    this.parCycle = const [],
    this.parNiveau = const [],
  });

  bool get isEmpty => ecole.isEmpty;

  @override
  List<Object?> get props => [
    anneeScolaire,
    cibleKey,
    cibleLibelle,
    cycles,
    situationAt,
    ecole,
    parCycle,
    parNiveau,
  ];
}
