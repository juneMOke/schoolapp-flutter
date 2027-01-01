import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';

enum ResultDocumentStatus { running, done, failed }

/// Ce que vaut un document terminé, relu à chaque lecture.
enum ResultDocumentValue {
  definitive('DEFINITIF'),
  provisional('PROVISOIRE'),
  outdated('A_REGENERER');

  const ResultDocumentValue(this.wire);
  final String wire;

  static ResultDocumentValue? fromWire(Object? value) =>
      values.where((v) => v.wire == value).firstOrNull;
}

class ResultDocumentFile extends Equatable {
  final int rank;
  final String name;
  final int pages;

  const ResultDocumentFile({
    required this.rank,
    required this.name,
    required this.pages,
  });

  @override
  List<Object?> get props => [rank, name, pages];
}

/// Une génération : sa demande, son avancement, puis ses fichiers. Aussi une
/// ligne de l'historique (sans [files]).
class ResultDocument extends Equatable {
  /// Le serveur a redémarré pendant la génération : on la relance.
  static const interruptedCode = 'DOCUMENT_INTERRUPTED';

  final String id;
  final ResultDocumentChoice choice;
  final String scopeLabel;
  final String? cibleLabel;
  final ResultDocumentStatus status;
  final ResultDocumentValue? value;
  final int classesDone;
  final int classesTotal;
  final int classes;
  final int students;
  final int pages;
  final DateTime? generatedAt;
  final String? generatedBy;
  final bool mine;
  final String? errorCode;
  final String? errorMessage;
  final List<ResultDocumentFile> files;

  /// Un provisoire se garde 24 heures ; ensuite la ligne reste seule.
  final bool filesAvailable;

  /// Imprimé depuis un autre écran : aucun fichier à rouvrir.
  final bool fromScreen;
  final bool isSpreadsheet;

  /// Ce qui n'est qu'une partie du document (« Français », « 5 élèves »).
  final String? partial;

  /// Le même document a été refait depuis.
  final bool replaced;

  const ResultDocument({
    required this.id,
    required this.choice,
    required this.scopeLabel,
    this.cibleLabel,
    required this.status,
    this.value,
    this.classesDone = 0,
    this.classesTotal = 0,
    this.classes = 0,
    this.students = 0,
    this.pages = 0,
    this.generatedAt,
    this.generatedBy,
    this.mine = false,
    this.errorCode,
    this.errorMessage,
    this.files = const [],
    this.filesAvailable = false,
    this.fromScreen = false,
    this.isSpreadsheet = false,
    this.partial,
    this.replaced = false,
  });

  bool get canOpen =>
      status == ResultDocumentStatus.done && filesAvailable && !fromScreen;

  /// Refaire le document entier : jamais un définitif qui s'ouvre encore
  /// (le serveur le refuserait), ni une partie qu'on ne sait pas redemander.
  bool get canRegenerate =>
      partial == null &&
      status != ResultDocumentStatus.running &&
      !(value == ResultDocumentValue.definitive && canOpen);

  @override
  List<Object?> get props => [
    id,
    choice,
    scopeLabel,
    cibleLabel,
    status,
    value,
    classesDone,
    classesTotal,
    classes,
    students,
    pages,
    generatedAt,
    generatedBy,
    mine,
    errorCode,
    errorMessage,
    files,
    filesAvailable,
    fromScreen,
    isSpreadsheet,
    partial,
    replaced,
  ];
}

/// Le filtre de l'historique : tout, à régénérer, ou un document.
class ResultDocumentsFilter extends Equatable {
  final ResultDocumentKind? kind;
  final bool outdatedOnly;
  final String search;

  const ResultDocumentsFilter({
    this.kind,
    this.outdatedOnly = false,
    this.search = '',
  });

  bool get isActive => kind != null || outdatedOnly || search.isNotEmpty;

  ResultDocumentsFilter withSearch(String value) => ResultDocumentsFilter(
    kind: kind,
    outdatedOnly: outdatedOnly,
    search: value.trim(),
  );

  Map<String, dynamic> toQuery() => {
    'document': ?kind?.wire,
    if (outdatedOnly) 'valeur': ResultDocumentValue.outdated.wire,
    if (search.isNotEmpty) 'q': search,
  };

  @override
  List<Object?> get props => [kind, outdatedOnly, search];
}

/// Une page de l'historique, et les chiffres de l'année (sans filtre).
class ResultDocumentsPage extends Equatable {
  final int generated;
  final DateTime? lastAt;
  final int outdated;

  /// La génération qui tourne dans l'école.
  final String? runningId;
  final int total;
  final List<ResultDocument> items;

  const ResultDocumentsPage({
    required this.generated,
    this.lastAt,
    required this.outdated,
    this.runningId,
    required this.total,
    required this.items,
  });

  @override
  List<Object?> get props => [
    generated,
    lastAt,
    outdated,
    runningId,
    total,
    items,
  ];
}
