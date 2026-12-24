import 'package:equatable/equatable.dart';

/// Les sept documents de Résultats ▸ Documents.
enum ResultDocumentKind {
  bulletins('BULLETINS', 'bulletins'),
  fiche('FICHE_CENTRALISATRICE', 'fiche-centralisatrice'),
  palmares('PALMARES', 'palmares'),
  cotes('GRILLE_NOTES', 'feuille-de-cotes'),
  classement('CLASSEMENT', 'classement'),
  evolution('EVOLUTION', 'evolution'),
  prix('PRIX', 'prix');

  const ResultDocumentKind(this.wire, this.word);

  final String wire;

  /// Le mot de l'adresse.
  final String word;

  static ResultDocumentKind? fromWire(Object? value) =>
      values.where((k) => k.wire == value).firstOrNull;

  static ResultDocumentKind? ofWord(String? word) =>
      values.where((k) => k.word == word).firstOrNull;

  /// Une page par élève : l'ordre des élèves se choisit.
  bool get perStudent => this == bulletins || this == evolution;

  /// L'année entière : ni un bulletin ni une fiche centralisatrice n'en a.
  bool get offersYear => this != bulletins && this != fiche;

  /// La fiche d'évolution reprend toutes les périodes ouvertes.
  bool get asksPeriod => this != evolution;

  List<ResultDocumentScope> get scopes => [
    for (final scope in ResultDocumentScope.values)
      if (switch (scope) {
        ResultDocumentScope.classroom => this != prix,
        ResultDocumentScope.student => perStudent,
        _ => true,
      })
        scope,
  ];
}

/// Pour qui : l'école, un cycle, un niveau, une classe, un élève.
enum ResultDocumentScope {
  school('SCHOOL', 'ecole'),
  cycle('CYCLE', 'cycle'),
  level('LEVEL', 'niveau'),
  classroom('CLASSROOM', 'classe'),
  student('STUDENT', 'eleve');

  const ResultDocumentScope(this.wire, this.word);

  final String wire;
  final String word;

  static ResultDocumentScope? fromWire(Object? value) =>
      values.where((s) => s.wire == value).firstOrNull;

  static ResultDocumentScope? ofWord(String? word) =>
      values.where((s) => s.word == word).firstOrNull;
}

enum ResultDocumentOrder {
  rank('RANG'),
  alphabetical('ALPHABETIQUE');

  const ResultDocumentOrder(this.wire);
  final String wire;

  static ResultDocumentOrder fromWire(Object? value) =>
      value == alphabetical.wire ? alphabetical : rank;
}

enum ResultDocumentPacking {
  single('UN_SEUL'),
  perClassroom('UN_PAR_CLASSE');

  const ResultDocumentPacking(this.wire);
  final String wire;

  static ResultDocumentPacking fromWire(Object? value) =>
      value == perClassroom.wire ? perClassroom : single;
}

/// Ce qu'on demande : le document, pour qui, quand, et sa mise en fichier.
class ResultDocumentChoice extends Equatable {
  final ResultDocumentKind kind;
  final ResultDocumentScope scope;

  /// Absent à l'école ; pour un élève, sa **classe**.
  final String? scopeId;
  final String? studentId;

  /// La clé opaque du serveur ; `null` pour une fiche d'évolution, ou tant
  /// que rien n'est choisi.
  final String? cibleKey;
  final ResultDocumentOrder order;
  final ResultDocumentPacking packing;

  const ResultDocumentChoice({
    this.kind = ResultDocumentKind.bulletins,
    this.scope = ResultDocumentScope.school,
    this.scopeId,
    this.studentId,
    this.cibleKey,
    this.order = ResultDocumentOrder.rank,
    this.packing = ResultDocumentPacking.single,
  });

  /// Assez précise pour être posée au serveur.
  bool get isComplete =>
      (scope == ResultDocumentScope.school || scopeId != null) &&
      (scope != ResultDocumentScope.student || studentId != null) &&
      (!kind.asksPeriod || cibleKey != null);

  ResultDocumentChoice copyWith({
    ResultDocumentKind? kind,
    ResultDocumentOrder? order,
    ResultDocumentPacking? packing,
  }) => ResultDocumentChoice(
    kind: kind ?? this.kind,
    scope: scope,
    scopeId: scopeId,
    studentId: studentId,
    cibleKey: cibleKey,
    order: order ?? this.order,
    packing: packing ?? this.packing,
  );

  ResultDocumentChoice withScope(
    ResultDocumentScope scope,
    String? scopeId, {
    String? studentId,
  }) => ResultDocumentChoice(
    kind: kind,
    scope: scope,
    scopeId: scope == ResultDocumentScope.school ? null : scopeId,
    studentId: scope == ResultDocumentScope.student ? studentId : null,
    cibleKey: cibleKey,
    order: order,
    packing: packing,
  );

  ResultDocumentChoice withCible(String? key) => ResultDocumentChoice(
    kind: kind,
    scope: scope,
    scopeId: scopeId,
    studentId: studentId,
    cibleKey: key,
    order: order,
    packing: packing,
  );

  /// Le corps d'une génération, et la question de l'aperçu.
  Map<String, dynamic> toWire(String academicYearId) => {
    'academicYearId': academicYearId,
    'document': kind.wire,
    'scope': scope.wire,
    'scopeId': ?scopeId,
    'studentId': ?studentId,
    if (kind.asksPeriod) 'cibleKey': ?cibleKey,
    if (kind.perStudent) 'ordre': order.wire,
    'fichier': packing.wire,
  };

  @override
  List<Object?> get props => [
    kind,
    scope,
    scopeId,
    studentId,
    cibleKey,
    order,
    packing,
  ];
}
