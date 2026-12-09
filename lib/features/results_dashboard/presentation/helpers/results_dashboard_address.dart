import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Le palmarès ouvert depuis le tableau de bord : par classe, ou les
/// meilleurs élèves de l'école.
enum ResultsPalmaresMode { classroom, school }

/// La question de la page, telle qu'elle vit dans l'adresse (règle 13) : un
/// F5 retrouve la cible, le périmètre et la vue.
///
/// La cible est une clé **opaque** : l'adresse la porte telle que le serveur
/// l'a fabriquée, et une valeur retouchée à la main est ignorée (le serveur
/// rendrait sa cible par défaut de toute façon).
class ResultsDashboardAddress extends Equatable {
  static const cibleParam = 'cible';
  static const scopeParam = 'perimetre';
  static const scopeIdParam = 'id';
  static const viewParam = 'vue';
  static const palmaresCibleParam = 'palmares';
  static const palmaresModeParam = 'liste';
  static const palmaresClassParam = 'classe';

  static const palmaresView = 'palmares';
  static const schoolMode = 'ecole';

  static const keys = [
    cibleParam,
    scopeParam,
    scopeIdParam,
    viewParam,
    palmaresCibleParam,
    palmaresModeParam,
    palmaresClassParam,
  ];

  static final _key = RegExp(r'^[A-Z0-9_:]{1,64}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final ResultsQuestion question;
  final bool palmares;
  final String? palmaresCible;
  final ResultsPalmaresMode palmaresMode;
  final String? palmaresClassroomId;

  const ResultsDashboardAddress({
    this.question = ResultsQuestion.opening,
    this.palmares = false,
    this.palmaresCible,
    this.palmaresMode = ResultsPalmaresMode.classroom,
    this.palmaresClassroomId,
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

  /// L'adresse d'un état ; une valeur par défaut n'y figure pas.
  Map<String, String?> toParams() => {
    cibleParam: question.cibleKey,
    scopeParam: _scopeWord(question.scope),
    scopeIdParam: question.scope == ResultsScope.school
        ? null
        : question.scopeId,
    viewParam: palmares ? palmaresView : null,
    palmaresCibleParam: palmares ? palmaresCible : null,
    palmaresModeParam: palmares && palmaresMode == ResultsPalmaresMode.school
        ? schoolMode
        : null,
    palmaresClassParam:
        palmares && palmaresMode == ResultsPalmaresMode.classroom
        ? palmaresClassroomId
        : null,
  };

  /// Lit une adresse, en retombant sur le défaut pour toute valeur douteuse :
  /// une adresse retouchée à la main ne doit jamais faire échouer l'écran.
  factory ResultsDashboardAddress.fromParams(Map<String, String?> values) {
    final key = _keyOf(values[cibleParam]);
    var scope = _scopeOf(values[scopeParam]);
    final id = values[scopeIdParam]?.trim();
    final validId = id != null && _uuid.hasMatch(id) ? id : null;
    if (scope != ResultsScope.school && validId == null) {
      scope = ResultsScope.school;
    }
    final palmares = values[viewParam] == palmaresView;
    final classId = values[palmaresClassParam]?.trim();
    return ResultsDashboardAddress(
      question: ResultsQuestion(
        cibleKey: key,
        scope: scope,
        scopeId: scope == ResultsScope.school ? null : validId,
      ),
      palmares: palmares,
      palmaresCible: palmares ? _keyOf(values[palmaresCibleParam]) : null,
      palmaresMode: values[palmaresModeParam] == schoolMode
          ? ResultsPalmaresMode.school
          : ResultsPalmaresMode.classroom,
      palmaresClassroomId: classId != null && _uuid.hasMatch(classId)
          ? classId
          : null,
    );
  }

  static String? _keyOf(String? raw) {
    final value = raw?.trim();
    return value != null && _key.hasMatch(value) ? value : null;
  }

  ResultsDashboardAddress copyWith({
    ResultsQuestion? question,
    bool? palmares,
    String? palmaresCible,
    ResultsPalmaresMode? palmaresMode,
    String? palmaresClassroomId,
  }) => ResultsDashboardAddress(
    question: question ?? this.question,
    palmares: palmares ?? this.palmares,
    palmaresCible: palmaresCible ?? this.palmaresCible,
    palmaresMode: palmaresMode ?? this.palmaresMode,
    palmaresClassroomId: palmaresClassroomId ?? this.palmaresClassroomId,
  );

  @override
  List<Object?> get props => [
    question,
    palmares,
    palmaresCible,
    palmaresMode,
    palmaresClassroomId,
  ];
}
