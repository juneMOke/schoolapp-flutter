import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';

enum DocumentsTab {
  generate('generer'),
  history('historique');

  const DocumentsTab(this.word);
  final String word;
}

/// La page telle qu'elle vit dans l'adresse (règle 13) : l'onglet et les
/// trois choix. Une valeur douteuse retombe sur le défaut ; l'ordre et la
/// mise en fichier n'y sont pas (options d'impression).
class DocumentsAddress extends Equatable {
  static const tabParam = 'onglet';
  static const kindParam = 'document';
  static const scopeParam = 'perimetre';
  static const scopeIdParam = 'id';
  static const studentParam = 'eleve';
  static const cibleParam = 'cible';

  static const keys = [
    tabParam,
    kindParam,
    scopeParam,
    scopeIdParam,
    studentParam,
    cibleParam,
  ];

  static final _key = RegExp(r'^[A-Z0-9_:]{1,64}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final DocumentsTab tab;
  final ResultDocumentChoice choice;

  const DocumentsAddress({
    this.tab = DocumentsTab.generate,
    this.choice = const ResultDocumentChoice(),
  });

  DocumentsAddress copyWith({
    DocumentsTab? tab,
    ResultDocumentChoice? choice,
  }) => DocumentsAddress(tab: tab ?? this.tab, choice: choice ?? this.choice);

  Map<String, String?> toParams() => {
    tabParam: tab == DocumentsTab.generate ? null : tab.word,
    kindParam: choice.kind == ResultDocumentKind.bulletins
        ? null
        : choice.kind.word,
    scopeParam: choice.scope == ResultDocumentScope.school
        ? null
        : choice.scope.word,
    scopeIdParam: choice.scopeId,
    studentParam: choice.studentId,
    cibleParam: choice.cibleKey,
  };

  /// [current] garde les options que l'adresse ne porte pas.
  factory DocumentsAddress.fromParams(
    Map<String, String?> values, {
    ResultDocumentChoice current = const ResultDocumentChoice(),
  }) {
    var scope =
        ResultDocumentScope.ofWord(values[scopeParam]) ??
        ResultDocumentScope.school;
    final id = _match(values[scopeIdParam], _uuid);
    if (id == null) scope = ResultDocumentScope.school;
    return DocumentsAddress(
      tab: values[tabParam] == DocumentsTab.history.word
          ? DocumentsTab.history
          : DocumentsTab.generate,
      choice: ResultDocumentChoice(
        kind:
            ResultDocumentKind.ofWord(values[kindParam]) ??
            ResultDocumentKind.bulletins,
        scope: scope,
        scopeId: scope == ResultDocumentScope.school ? null : id,
        studentId: scope == ResultDocumentScope.student
            ? _match(values[studentParam], _uuid)
            : null,
        cibleKey: _match(values[cibleParam], _key),
        order: current.order,
        packing: current.packing,
      ),
    );
  }

  static String? _match(String? raw, RegExp pattern) {
    final value = raw?.trim();
    return value != null && pattern.hasMatch(value) ? value : null;
  }

  @override
  List<Object?> get props => [tab, choice];
}
