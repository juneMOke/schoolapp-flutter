import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';

/// Une option d'une liste de temps (R1, R2).
class ResultsTimeOption extends Equatable {
  final String cibleKey;
  final String libelle;
  final ResultsStatut statut;
  final bool selectable;

  /// Les codes couverts (« P3 + P4 ») sous le libellé.
  final String? covers;

  /// « Tout le 2ème trimestre », « Toute l'année » : le groupe entier en tête
  /// de la seconde liste.
  final bool whole;

  const ResultsTimeOption({
    required this.cibleKey,
    required this.libelle,
    required this.statut,
    required this.selectable,
    this.covers,
    this.whole = false,
  });

  @override
  List<Object?> get props => [
    cibleKey,
    libelle,
    statut,
    selectable,
    covers,
    whole,
  ];
}

/// Le rôle de la première liste.
enum ResultsTimeKind { trimester, semester, etape, year }

/// Les deux listes de temps, déduites de la réponse — jamais de la clé, que
/// le front ne décode pas. Seules les cibles **offertes** au périmètre sont
/// sélectionnables (`entete.ciblesOffertes`).
class ResultsTimeChoices {
  final ResultsTimeKind kind;
  final List<ResultsTimeOption> first;
  final ResultsTimeOption? firstSelected;

  /// Vide en étapes (une seule liste) et en rythme mixte à l'école.
  final List<ResultsTimeOption> second;
  final ResultsTimeOption? secondSelected;

  const ResultsTimeChoices({
    required this.kind,
    required this.first,
    this.firstSelected,
    this.second = const [],
    this.secondSelected,
  });

  bool get single => second.isEmpty;

  factory ResultsTimeChoices.of(ResultsDashboard dashboard) =>
      ResultsTimeChoices.from(
        current: dashboard.entete.cibleKey,
        offered: dashboard.entete.ciblesOffertes,
        frises: dashboard.frises,
        mixed: dashboard.entete.rythmesMixtes,
      );

  /// Les listes d'une réponse quelconque (tableau de bord, Résultats par
  /// classe) : la cible affichée, les cibles offertes et les frises.
  factory ResultsTimeChoices.from({
    required String current,
    required List<ResultsCibleOption> offered,
    required List<ResultsFrise> frises,
    bool mixed = false,
  }) {
    final header = _Offer(offered);
    final frise = frises.length == 1 ? frises.first : null;
    final inFrise = <String>{
      for (final f in frises)
        for (final g in f.groupes) ...[
          ?g.cibleKey,
          for (final c in g.cases) c.cibleKey,
        ],
    };
    // Ce qui n'est dans aucune frise : l'année (et rien d'autre à ce jour).
    final years = [
      for (final o in offered)
        if (!inFrise.contains(o.cibleKey))
          _option(header, o.cibleKey, o.libelle, o.statut),
    ];

    // Rythme mixte à l'école, ou réponse sans frise : la seule liste offerte.
    if (frise == null || mixed) {
      final all = [
        for (final o in offered)
          _option(header, o.cibleKey, o.libelle, o.statut),
      ];
      return ResultsTimeChoices(
        kind: ResultsTimeKind.year,
        first: all,
        firstSelected: _find(all, current),
      );
    }

    if (frise.isFlat) {
      final steps = [
        for (final c in frise.cases)
          _option(header, c.cibleKey, c.libelle, c.statut),
        ...years,
      ];
      return ResultsTimeChoices(
        kind: ResultsTimeKind.etape,
        first: steps,
        firstSelected: _find(steps, current),
      );
    }

    final groups = [
      for (final g in frise.groupes)
        if (g.cibleKey != null)
          _option(
            header,
            g.cibleKey!,
            g.libelle ?? '',
            g.statut ?? ResultsStatut.unknown,
            covers: g.cases.map((c) => c.code).join(' + '),
          ),
    ];
    final yearSelected = _find(years, current);
    final group = yearSelected == null ? _groupOf(frise, current) : null;
    final firstSelected =
        yearSelected ??
        (group?.cibleKey == null ? null : _find(groups, group!.cibleKey!));

    final List<ResultsTimeOption> second;
    if (yearSelected != null) {
      second = [
        ResultsTimeOption(
          cibleKey: yearSelected.cibleKey,
          libelle: yearSelected.libelle,
          statut: yearSelected.statut,
          selectable: yearSelected.selectable,
          whole: true,
        ),
        ...groups,
      ];
    } else if (group != null) {
      second = [
        _option(
          header,
          group.cibleKey!,
          group.libelle ?? '',
          group.statut ?? ResultsStatut.unknown,
          whole: true,
        ),
        for (final c in group.cases)
          _option(header, c.cibleKey, c.libelle, c.statut),
      ];
    } else {
      second = const [];
    }
    return ResultsTimeChoices(
      kind: frise.rythme == ResultsRythme.semester
          ? ResultsTimeKind.semester
          : ResultsTimeKind.trimester,
      first: [...groups, ...years],
      firstSelected: firstSelected,
      second: second,
      secondSelected: _find(second, current),
    );
  }

  /// La cible que choisir un groupe sélectionne (R1) : sa dernière période
  /// close, sinon sa période en cours, sinon le groupe entier.
  static String defaultFor(ResultsDashboard dashboard, String groupKey) =>
      defaultIn(dashboard.frises, dashboard.entete.ciblesOffertes, groupKey);

  /// [defaultFor] sur les frises et les cibles offertes d'une réponse
  /// quelconque.
  static String defaultIn(
    List<ResultsFrise> frises,
    List<ResultsCibleOption> offeredOptions,
    String groupKey,
  ) {
    for (final frise in frises) {
      for (final group in frise.groupes) {
        if (group.cibleKey != groupKey) continue;
        final offered = {
          for (final o in offeredOptions)
            if (o.selectable) o.cibleKey,
        };
        final closed = group.cases.lastWhere(
          (c) => c.statut.isClosed && offered.contains(c.cibleKey),
          orElse: () => group.cases.firstWhere(
            (c) =>
                c.statut == ResultsStatut.enCours &&
                offered.contains(c.cibleKey),
            orElse: () => const ResultsFriseCase(
              cibleKey: '',
              code: '',
              libelle: '',
              statut: ResultsStatut.unknown,
            ),
          ),
        );
        return closed.cibleKey.isEmpty ? groupKey : closed.cibleKey;
      }
    }
    return groupKey;
  }

  static ResultsFriseGroup? _groupOf(ResultsFrise frise, String key) {
    for (final group in frise.groupes) {
      if (group.cibleKey == key) return group;
      if (group.cases.any((c) => c.cibleKey == key)) return group;
    }
    return null;
  }

  static ResultsTimeOption _option(
    _Offer header,
    String key,
    String libelle,
    ResultsStatut statut, {
    String? covers,
    bool whole = false,
  }) {
    final offered = header.option(key);
    return ResultsTimeOption(
      cibleKey: key,
      libelle: libelle,
      statut: statut,
      selectable: offered != null && offered.selectable,
      covers: covers,
      whole: whole,
    );
  }

  static ResultsTimeOption? _find(List<ResultsTimeOption> options, String key) {
    for (final option in options) {
      if (option.cibleKey == key) return option;
    }
    return null;
  }
}

/// Les cibles offertes, lues par clé.
class _Offer {
  final List<ResultsCibleOption> options;

  const _Offer(this.options);

  ResultsCibleOption? option(String key) {
    for (final option in options) {
      if (option.cibleKey == key) return option;
    }
    return null;
  }
}
