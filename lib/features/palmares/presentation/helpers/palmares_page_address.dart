import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Les trois onglets du palmarès (spec v2, B).
enum PalmaresTab {
  proclamation('proclamation'),
  prizes('prix'),
  grid('cotes');

  const PalmaresTab(this.word);

  /// Le mot de l'adresse.
  final String word;

  /// Les mots des onglets d'avant la v2 restent compris.
  static PalmaresTab of(String? word) => switch (word) {
    'grille' => grid,
    'meilleurs' || 'branches' => prizes,
    _ => values.where((t) => t.word == word).firstOrNull ?? proclamation,
  };
}

/// Pour qui les prix sont décernés (R7) : le niveau de la classe, son cycle,
/// ou toute l'école.
enum PalmaresPrizeScope {
  level('niveau'),
  cycle('cycle'),
  school('ecole');

  const PalmaresPrizeScope(this.word);
  final String word;

  static PalmaresPrizeScope of(String? word) =>
      values.where((s) => s.word == word).firstOrNull ?? level;
}

/// La page telle qu'elle vit dans l'adresse (règle 13) : la classe, le temps,
/// l'onglet, le périmètre des prix et l'élève ouvert.
///
/// Un lien du tableau de bord peut nommer un périmètre plus large
/// (`perimetre`, `id`) : il se lit dans [origin], la page en ouvre la
/// première classe et l'adresse ne garde qu'elle. Une valeur douteuse retombe
/// sur le défaut.
class PalmaresPageAddress extends Equatable {
  static const classParam = 'classe';
  static const cibleParam = 'cible';
  static const tabParam = 'onglet';
  static const prizesParam = 'prix';
  static const studentParam = 'eleve';
  static const scopeParam = 'perimetre';
  static const scopeIdParam = 'id';

  static const keys = [
    classParam,
    cibleParam,
    tabParam,
    prizesParam,
    studentParam,
    scopeParam,
    scopeIdParam,
  ];

  static final _key = RegExp(r'^[A-Z0-9_:]{1,64}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final String? classroomId;
  final String? cibleKey;
  final PalmaresTab tab;
  final PalmaresPrizeScope prizes;
  final String? studentId;

  /// Le périmètre demandé par un lien, sans classe nommée.
  final ResultsQuestion? origin;

  const PalmaresPageAddress({
    this.classroomId,
    this.cibleKey,
    this.tab = PalmaresTab.proclamation,
    this.prizes = PalmaresPrizeScope.level,
    this.studentId,
    this.origin,
  });

  /// Une valeur par défaut n'y figure pas ; le périmètre d'un lien non plus.
  Map<String, String?> toParams() => {
    classParam: classroomId,
    cibleParam: cibleKey,
    tabParam: tab == PalmaresTab.proclamation ? null : tab.word,
    prizesParam: prizes == PalmaresPrizeScope.level ? null : prizes.word,
    studentParam: studentId,
    scopeParam: null,
    scopeIdParam: null,
  };

  /// Le lien d'une page qui porte la même question (tableau de bord).
  static Map<String, String> linkTo(ResultsQuestion question) => {
    cibleParam: ?question.cibleKey,
    if (question.scope == ResultsScope.classroom)
      classParam: ?question.scopeId
    else if (question.scope != ResultsScope.school) ...{
      scopeParam: question.scope == ResultsScope.cycle ? 'cycle' : 'niveau',
      scopeIdParam: ?question.scopeId,
    },
  };

  factory PalmaresPageAddress.fromParams(Map<String, String?> values) {
    final scope = switch (values[scopeParam]) {
      'cycle' => ResultsScope.cycle,
      'niveau' => ResultsScope.level,
      'classe' => ResultsScope.classroom,
      _ => ResultsScope.school,
    };
    final id = _uuidOf(values[scopeIdParam]);
    final room =
        _uuidOf(values[classParam]) ??
        (scope == ResultsScope.classroom ? id : null);
    final wide = scope == ResultsScope.cycle || scope == ResultsScope.level;
    return PalmaresPageAddress(
      classroomId: room,
      cibleKey: _keyOf(values[cibleParam]),
      tab: PalmaresTab.of(values[tabParam]),
      prizes: PalmaresPrizeScope.of(values[prizesParam]),
      studentId: _uuidOf(values[studentParam]),
      origin: room == null && wide && id != null
          ? ResultsQuestion(scope: scope, scopeId: id)
          : null,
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
  List<Object?> get props => [
    classroomId,
    cibleKey,
    tab,
    prizes,
    studentId,
    origin,
  ];
}
