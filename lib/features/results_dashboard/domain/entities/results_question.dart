import 'package:equatable/equatable.dart';

/// Le périmètre de la page : toute l'école, un cycle, un niveau, une classe.
enum ResultsScope {
  school('SCHOOL'),
  cycle('CYCLE'),
  level('LEVEL'),
  classroom('CLASSROOM');

  const ResultsScope(this.wire);

  final String wire;

  static ResultsScope? fromWire(Object? value) {
    for (final scope in values) {
      if (scope.wire == value) return scope;
    }
    return null;
  }

  /// Le cran au-dessus (fil d'Ariane, R6) ; `null` à l'école.
  ResultsScope? get parent => switch (this) {
    ResultsScope.school => null,
    ResultsScope.cycle => ResultsScope.school,
    ResultsScope.level => ResultsScope.cycle,
    ResultsScope.classroom => ResultsScope.level,
  };
}

/// La question posée au serveur : une cible (clé opaque, jamais décodée) et un
/// périmètre. Sans cible, le serveur choisit la sienne (§2.1 du contrat).
class ResultsQuestion extends Equatable {
  /// La clé que le serveur a fabriquée ; `null` = « sa cible par défaut ».
  final String? cibleKey;
  final ResultsScope scope;

  /// Absent à l'école, requis ailleurs.
  final String? scopeId;

  const ResultsQuestion({
    this.cibleKey,
    this.scope = ResultsScope.school,
    this.scopeId,
  });

  /// Sans cible, l'étape à ouvrir est la dernière scellée (règles communes
  /// §5) ; sans ce mot, le serveur garde son défaut v1.
  static const defaultCible = 'DERNIERE_SCELLEE';

  /// À l'école, quand ses cycles n'ont pas le même rythme : le serveur répond
  /// tout de suite sur le premier cycle, au lieu d'un `422` à reposer. Un
  /// serveur plus ancien l'ignore.
  static const firstCycleFallback = 'PREMIER_CYCLE';

  /// La question sans cible : la page s'ouvre sur ce que le serveur propose.
  static const ResultsQuestion opening = ResultsQuestion();

  /// L'année entière de l'école : la seule cible commune quand ses cycles
  /// mêlent trimestres, semestres ou étapes.
  static const ResultsQuestion schoolYear = ResultsQuestion(cibleKey: 'ANNEE');

  /// Bien formée : un id hors école, aucun à l'école. Une adresse retouchée
  /// à la main qui ne l'est pas retombe sur l'école.
  bool get isWellFormed =>
      scope == ResultsScope.school ? scopeId == null : scopeId != null;

  ResultsQuestion withCible(String? key) =>
      ResultsQuestion(cibleKey: key, scope: scope, scopeId: scopeId);

  /// Changer de périmètre garde la cible : le serveur la refuse (422) si elle
  /// n'y est pas offerte, et rend la sienne.
  ResultsQuestion withScope(ResultsScope scope, String? scopeId) =>
      ResultsQuestion(
        cibleKey: cibleKey,
        scope: scope,
        scopeId: scope == ResultsScope.school ? null : scopeId,
      );

  /// La question à laquelle [served] répond : l'école demandée, un cycle servi.
  /// Sinon elle-même.
  ResultsQuestion answeredBy(ResultsQuestion served) =>
      scope == ResultsScope.school &&
          served.scope != ResultsScope.school &&
          served.isWellFormed
      ? served
      : this;

  Map<String, dynamic> toQuery(String academicYearId) => {
    'academicYearId': academicYearId,
    'cibleKey': ?cibleKey,
    if (cibleKey == null) 'defaut': defaultCible,
    'scope': scope.wire,
    if (scope == ResultsScope.school) 'repli': firstCycleFallback,
    if (scope != ResultsScope.school) 'scopeId': ?scopeId,
  };

  Map<String, dynamic> toJson() => {
    'cibleKey': cibleKey,
    'scope': scope.wire,
    'scopeId': scopeId,
  };

  static ResultsQuestion? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final scope = ResultsScope.fromWire(raw['scope']);
    if (scope == null) return null;
    final cible = raw['cibleKey'];
    final id = raw['scopeId'];
    return ResultsQuestion(
      cibleKey: cible is String ? cible : null,
      scope: scope,
      scopeId: id is String ? id : null,
    );
  }

  @override
  List<Object?> get props => [cibleKey, scope, scopeId];
}
