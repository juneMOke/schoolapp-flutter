import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Les quatre onglets du palmarès (I3).
enum PalmaresTab {
  byClass('classe'),
  grid('grille'),
  leaders('meilleurs'),
  branches('branches');

  const PalmaresTab(this.word);

  /// Le mot de l'adresse.
  final String word;

  static PalmaresTab of(String? word) =>
      values.where((t) => t.word == word).firstOrNull ?? byClass;
}

/// La page telle qu'elle vit dans l'adresse (règle 13) : périmètre, période,
/// onglet et, pour la grille, la classe affichée. Les mots du périmètre sont
/// ceux du tableau de bord (`perimetre`, `id`, `cible`).
///
/// Une valeur douteuse retombe sur le défaut : une adresse retouchée à la
/// main ne fait jamais échouer l'écran. L'ancienne adresse `?classe=…`
/// (palmarès d'avant la v1) ouvre la classe.
class PalmaresPageAddress extends Equatable {
  static const cibleParam = 'cible';
  static const scopeParam = 'perimetre';
  static const scopeIdParam = 'id';
  static const tabParam = 'onglet';
  static const gridClassParam = 'grille';
  static const legacyClassParam = 'classe';

  static const keys = [
    cibleParam,
    scopeParam,
    scopeIdParam,
    tabParam,
    gridClassParam,
    legacyClassParam,
  ];

  static final _key = RegExp(r'^[A-Z0-9_:]{1,64}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final ResultsQuestion question;
  final PalmaresTab tab;
  final String? gridClassroomId;

  const PalmaresPageAddress({
    this.question = ResultsQuestion.opening,
    this.tab = PalmaresTab.byClass,
    this.gridClassroomId,
  });

  static String? _scopeWord(ResultsScope scope) => switch (scope) {
    ResultsScope.school => null,
    ResultsScope.cycle => 'cycle',
    ResultsScope.level => 'niveau',
    ResultsScope.classroom => 'classe',
  };

  static ResultsScope _scopeOf(String? word) => switch (word) {
    'cycle' => ResultsScope.cycle,
    'niveau' => ResultsScope.level,
    'classe' => ResultsScope.classroom,
    _ => ResultsScope.school,
  };

  /// Une valeur par défaut n'y figure pas. La classe de la grille ne s'écrit
  /// que sur l'onglet Grille, et seulement si le périmètre n'est pas déjà
  /// cette classe.
  Map<String, String?> toParams() => {
    cibleParam: question.cibleKey,
    scopeParam: _scopeWord(question.scope),
    scopeIdParam: question.scope == ResultsScope.school
        ? null
        : question.scopeId,
    tabParam: tab == PalmaresTab.byClass ? null : tab.word,
    gridClassParam:
        tab == PalmaresTab.grid && question.scope != ResultsScope.classroom
        ? gridClassroomId
        : null,
    legacyClassParam: null,
  };

  factory PalmaresPageAddress.fromParams(Map<String, String?> values) {
    var scope = _scopeOf(values[scopeParam]);
    var id = _uuidOf(values[scopeIdParam]);
    final legacy = _uuidOf(values[legacyClassParam]);
    if (values[scopeParam] == null && legacy != null) {
      scope = ResultsScope.classroom;
      id = legacy;
    }
    if (scope != ResultsScope.school && id == null) scope = ResultsScope.school;
    return PalmaresPageAddress(
      question: ResultsQuestion(
        cibleKey: _keyOf(values[cibleParam]),
        scope: scope,
        scopeId: scope == ResultsScope.school ? null : id,
      ),
      tab: PalmaresTab.of(values[tabParam]),
      gridClassroomId: _uuidOf(values[gridClassParam]),
    );
  }

  static String? _keyOf(String? raw) {
    final value = raw?.trim();
    return value != null && _key.hasMatch(value) ? value : null;
  }

  static String? _uuidOf(String? raw) {
    final value = raw?.trim();
    return value != null && _uuid.hasMatch(value) ? value : null;
  }

  @override
  List<Object?> get props => [question, tab, gridClassroomId];
}
