import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// La décision de fin d'année, lue sur le bulletin annuel scellé (PD2) :
/// jamais recalculée, jamais tirée de l'issue d'inscription.
enum PalmaresDecision {
  passe('PASSE'),
  double_('DOUBLE');

  const PalmaresDecision(this.wire);
  final String wire;

  /// `null` hors année, sans bulletin terminal scellé, ou code inconnu.
  static PalmaresDecision? fromWire(Object? value) {
    for (final decision in values) {
      if (decision.wire == value) return decision;
    }
    return null;
  }
}

/// Le périmètre sur lequel porte la liste principale des meilleurs élèves :
/// le niveau de la classe quand une classe est choisie (P13).
class PalmaresRankingScope extends Equatable {
  final ResultsScope scope;
  final String? id;
  final String libelle;

  const PalmaresRankingScope({
    required this.scope,
    this.id,
    required this.libelle,
  });

  @override
  List<Object?> get props => [scope, id, libelle];
}

/// L'en-tête des réponses au périmètre (proclamation, branches, meilleurs) :
/// celui du tableau de bord, plus les motifs agrégés et le nombre de classes.
class PalmaresScopeHeader extends Equatable {
  final ResultsHeader base;
  final String? academicYearId;
  final String? cibleCode;
  final List<ResultsMotif> motifs;
  final int classes;
  final PalmaresRankingScope? classementSur;

  const PalmaresScopeHeader({
    required this.base,
    this.academicYearId,
    this.cibleCode,
    this.motifs = const [],
    this.classes = 0,
    this.classementSur,
  });

  bool get provisoire => base.provisoire;

  /// Les motifs qui rendent le palmarès provisoire (sans l'avis informatif).
  List<ResultsMotif> get blocking => [
    for (final m in motifs)
      if (!m.informative) m,
  ];

  @override
  List<Object?> get props => [
    base,
    academicYearId,
    cibleCode,
    motifs,
    classes,
    classementSur,
  ];
}
