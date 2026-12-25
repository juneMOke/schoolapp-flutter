import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';

/// Une suggestion « Prêt à imprimer » : elle remplit les trois choix.
enum DocumentSuggestionReason { closedPeriod, onePagePerClass, currentPeriod }

typedef DocumentSuggestion = ({
  ResultDocumentKind kind,
  String cibleKey,
  String cibleLabel,
  DocumentSuggestionReason reason,
});

/// Ce qu'un choix permet : les étapes offertes, celle par défaut, et le
/// retour au plus proche quand un changement rend un choix impossible.
class DocumentsChoices {
  final List<ResultsFrise> frises;
  final ResultsScopeCatalog catalog;

  /// Les prix sont réservés à `academics.stats.read`.
  final bool showPrizes;

  const DocumentsChoices({
    required this.frises,
    required this.catalog,
    this.showPrizes = true,
  });

  List<ResultDocumentKind> get kinds => [
    for (final kind in ResultDocumentKind.values)
      if (showPrizes || kind != ResultDocumentKind.prix) kind,
  ];

  /// Une étape au moins a commencé : il y a quelque chose à imprimer.
  bool get hasPeriods =>
      frises.any((f) => f.cases.any((c) => c.selectionnable));

  ResultsScopePath pathOf(ResultDocumentChoice choice) {
    switch (choice.scope) {
      case ResultDocumentScope.school:
        return (cycleId: null, levelId: null, classroomId: null);
      case ResultDocumentScope.cycle:
        return (cycleId: choice.scopeId, levelId: null, classroomId: null);
      case ResultDocumentScope.level:
        return (
          cycleId: _cycleOf(choice.scopeId),
          levelId: choice.scopeId,
          classroomId: null,
        );
      case ResultDocumentScope.classroom:
      case ResultDocumentScope.student:
        return catalog.pathOfClassroom(choice.scopeId);
    }
  }

  String? _cycleOf(String? levelId) =>
      catalog.levels.where((l) => l.id == levelId).firstOrNull?.parentId;

  /// Les cycles qui ont une classe ; tous, tant que les classes ne sont pas
  /// lues.
  List<ResultsScopeItem> get cycles {
    final filled = [
      for (final c in catalog.cycles)
        if (levelsOf(c.id).isNotEmpty) c,
    ];
    return filled.isEmpty ? catalog.cycles : filled;
  }

  /// Les niveaux d'un cycle qui ont une classe.
  List<ResultsScopeItem> levelsOf(String? cycleId) {
    final filled = {for (final c in catalog.classrooms) c.parentId};
    return [
      for (final l in catalog.levelsOf(cycleId))
        if (filled.contains(l.id)) l,
    ];
  }

  /// Les frises du périmètre : en rythmes mixtes, celle du cycle choisi.
  List<ResultsFrise> frisesOf(ResultDocumentChoice choice) {
    final cycle = pathOf(choice).cycleId;
    if (cycle == null) return frises;
    final own = [
      for (final f in frises)
        if (f.cycles.any((c) => c.id == cycle)) f,
    ];
    return own.isEmpty ? frises : own;
  }

  /// Les prix classent tout le périmètre ensemble : à rythmes mêlés, seule
  /// l'année est commune (contrat §1).
  bool yearOnly(ResultDocumentChoice choice) =>
      choice.kind == ResultDocumentKind.prix && frisesOf(choice).length > 1;

  /// Une clé que ce document accepte, dans ce périmètre.
  bool offers(ResultDocumentChoice choice, String key) => frisesOf(choice).any(
    (f) =>
        (!yearOnly(choice) &&
            f.groupes.any(
              (g) =>
                  (g.cibleKey == key && g.selectionnable) ||
                  g.cases.any((c) => c.cibleKey == key && c.selectionnable),
            )) ||
        (choice.kind.offersYear &&
            f.annee?.cibleKey == key &&
            f.annee!.selectionnable),
  );

  static bool _complete(ResultsFriseGroup g) =>
      g.cibleKey != null &&
      g.selectionnable &&
      g.cases.isNotEmpty &&
      g.cases.every((c) => c.statut.isClosed);

  static ResultsFriseGroup? _lastTerm(ResultsFrise f) =>
      f.groupes.where(_complete).lastOrNull;

  static ResultsFriseCase? _lastClosed(ResultsFrise f) =>
      f.cases.where((c) => c.statut.isClosed && c.selectionnable).lastOrNull;

  static ResultsFriseCase? _current(ResultsFrise f) =>
      f.cases.where((c) => c.selectionnable && !c.statut.isClosed).lastOrNull;

  /// Le dernier trimestre dont les périodes sont closes, sinon la dernière
  /// période close, sinon celle en cours.
  String? defaultCible(ResultDocumentChoice choice) {
    if (yearOnly(choice)) {
      return frisesOf(choice)
          .map((f) => f.annee)
          .where((a) => a != null && a.selectionnable)
          .firstOrNull
          ?.cibleKey;
    }
    for (final f in frisesOf(choice)) {
      final key =
          _lastTerm(f)?.cibleKey ??
          _lastClosed(f)?.cibleKey ??
          _current(f)?.cibleKey;
      if (key != null) return key;
    }
    return null;
  }

  /// Le choix **valable** le plus proche : un document sans l'élève remonte à
  /// la classe, des prix remontent au niveau, une étape non offerte laisse
  /// place à celle par défaut.
  ResultDocumentChoice settle(ResultDocumentChoice raw) {
    var choice = raw;
    if (!kinds.contains(choice.kind)) {
      choice = choice.copyWith(kind: ResultDocumentKind.bulletins);
    }
    if (!choice.kind.scopes.contains(choice.scope)) {
      choice = choice.kind == ResultDocumentKind.prix
          ? choice.withScope(ResultDocumentScope.level, pathOf(choice).levelId)
          : choice.withScope(ResultDocumentScope.classroom, choice.scopeId);
    }
    if (!_known(choice)) {
      choice = choice.withScope(ResultDocumentScope.school, null);
    }
    if (!choice.kind.asksPeriod) return choice.withCible(null);
    final key = choice.cibleKey;
    return key != null && offers(choice, key)
        ? choice
        : choice.withCible(defaultCible(choice));
  }

  /// Un périmètre d'une autre école ou d'une autre année n'est pas suivi.
  /// Tant que les listes ne sont pas lues, il garde le bénéfice du doute.
  bool _known(ResultDocumentChoice choice) {
    final id = choice.scopeId;
    if (choice.scope == ResultDocumentScope.school) return true;
    if (id == null) return false;
    final items = switch (choice.scope) {
      ResultDocumentScope.cycle => catalog.cycles,
      ResultDocumentScope.level => catalog.levels,
      _ => catalog.classrooms,
    };
    return items.isEmpty || items.any((i) => i.id == id);
  }

  /// Passe à un autre périmètre, sur la première entrée de la branche où l'on
  /// se trouve.
  ResultDocumentChoice scoped(
    ResultDocumentChoice choice,
    ResultDocumentScope scope,
  ) {
    final path = pathOf(choice);
    final open = cycles;
    final cycle = open.any((c) => c.id == path.cycleId)
        ? path.cycleId
        : open.firstOrNull?.id;
    final level = path.levelId ?? levelsOf(cycle).firstOrNull?.id;
    final room =
        path.classroomId ?? catalog.classroomsOf(level).firstOrNull?.id;
    return choice.withScope(scope, switch (scope) {
      ResultDocumentScope.school => null,
      ResultDocumentScope.cycle => cycle,
      ResultDocumentScope.level => level,
      _ => room,
    });
  }

  /// Jusqu'à trois suggestions selon le moment de l'année (R2).
  List<DocumentSuggestion> get suggestions {
    final f = frises.firstOrNull;
    if (f == null) return const [];
    final closed = _lastClosed(f);
    final term = _lastTerm(f);
    final current = _current(f);
    return [
      if (closed != null)
        (
          kind: ResultDocumentKind.bulletins,
          cibleKey: closed.cibleKey,
          cibleLabel: closed.code,
          reason: DocumentSuggestionReason.closedPeriod,
        ),
      if (term != null)
        (
          kind: ResultDocumentKind.palmares,
          cibleKey: term.cibleKey!,
          cibleLabel: term.libelle ?? '',
          reason: DocumentSuggestionReason.onePagePerClass,
        ),
      if (current != null)
        (
          kind: ResultDocumentKind.fiche,
          cibleKey: current.cibleKey,
          cibleLabel: current.code,
          reason: DocumentSuggestionReason.currentPeriod,
        ),
    ];
  }

  /// Le nom d'une étape : « 2ème trimestre », « 4ème période » ; `null` pour
  /// l'année ou une clé inconnue.
  String? cibleLabel(String? key) {
    for (final f in frises) {
      for (final g in f.groupes) {
        if (key != null && g.cibleKey == key) return g.libelle;
        for (final c in g.cases) {
          if (c.cibleKey == key) return c.libelle;
        }
      }
    }
    return null;
  }

  bool isYear(String? key) =>
      key != null && frises.any((f) => f.annee?.cibleKey == key);
}
