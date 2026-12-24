import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';

/// Une classe du document et ce qui la rend provisoire.
class ResultDocumentClass extends Equatable {
  final String classroomId;
  final String label;
  final bool provisional;

  /// Vide sur une classe provisoire : ses notes sont closes, il reste à
  /// sceller.
  final List<ResultsMotif> motifs;

  const ResultDocumentClass({
    required this.classroomId,
    required this.label,
    required this.provisional,
    this.motifs = const [],
  });

  @override
  List<Object?> get props => [classroomId, label, provisional, motifs];
}

/// Ce que donnerait la génération, avant de la lancer.
class ResultDocumentPreview extends Equatable {
  final String scopeLabel;
  final String? cibleLabel;
  final int classes;
  final int students;

  /// Exact à une page par élève, une estimation sinon.
  final int pages;
  final bool isFinal;
  final int provisionalClasses;

  /// Les classes laissées de côté : autre rythme, sans cours ou sans élève.
  final int ignoredClasses;
  final List<ResultDocumentClass> detail;

  /// Le même document, définitif et toujours valable, déjà généré.
  final String? existingId;
  final DateTime? existingAt;

  const ResultDocumentPreview({
    required this.scopeLabel,
    this.cibleLabel,
    required this.classes,
    required this.students,
    required this.pages,
    required this.isFinal,
    this.provisionalClasses = 0,
    this.ignoredClasses = 0,
    this.detail = const [],
    this.existingId,
    this.existingAt,
  });

  @override
  List<Object?> get props => [
    scopeLabel,
    cibleLabel,
    classes,
    students,
    pages,
    isFinal,
    provisionalClasses,
    ignoredClasses,
    detail,
    existingId,
    existingAt,
  ];
}
