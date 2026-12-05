import 'package:equatable/equatable.dart';

/// Pourquoi une devise n'a **pas** de pourcentage de tendance.
///
/// Le serveur nomme la cause ; le libellé appartient à l'écran. Une valeur
/// inconnue rend `null` : la tuile se tait plutôt que d'expliquer à faux.
enum FeesTrendUnavailableReason {
  /// La fenêtre commence après aujourd'hui : rien à comparer encore.
  notStarted,

  /// La période comparée tomberait avant la rentrée (on ne compare pas deux
  /// campagnes de frais) ; sur l'année, l'école n'a pas d'année précédente.
  beforeSchoolYear,

  /// La période comparée existe mais n'a rien perçu : « +∞ % » serait faux.
  previousPeriodEmpty;

  static FeesTrendUnavailableReason? fromWire(Object? raw) =>
      switch (raw is String ? raw.trim().toUpperCase() : null) {
        'NOT_STARTED' => FeesTrendUnavailableReason.notStarted,
        'BEFORE_SCHOOL_YEAR' => FeesTrendUnavailableReason.beforeSchoolYear,
        'PREVIOUS_PERIOD_EMPTY' =>
          FeesTrendUnavailableReason.previousPeriodEmpty,
        _ => null,
      };
}

/// Une plage comparée et ce qu'elle a perçu, en centimes de la devise du bloc.
class FeesTrendSpan extends Equatable {
  final DateTime from;
  final DateTime to;
  final int total;

  const FeesTrendSpan({
    required this.from,
    required this.to,
    required this.total,
  });

  bool get isSingleDay =>
      from.year == to.year && from.month == to.month && from.day == to.day;

  @override
  List<Object?> get props => [from, to, total];
}

/// La tendance d'une devise, **à nombre de jours égal** (FRA-02).
///
/// Les deux plages sont rendues par le serveur pour que l'écran les écrive :
/// « −12 % » sans dire contre quoi serait invérifiable. Sur la journée, la
/// comparaison se fait contre le **même jour de la semaine précédente** (J−7),
/// jamais contre la veille — un lundi comparé au dimanche ne dit rien.
class FeesTrend extends Equatable {
  /// Entier arrondi ; `null` = pas de pourcentage, **jamais** « 0 % ».
  final int? percent;

  final FeesTrendUnavailableReason? unavailableReason;

  /// La plage regardée ; `null` seulement quand elle n'a pas commencé.
  final FeesTrendSpan? current;

  /// La plage comparée ; rendue même vide (`previousPeriodEmpty`), `null`
  /// quand aucune période n'est comparable.
  final FeesTrendSpan? previous;

  const FeesTrend({
    this.percent,
    this.unavailableReason,
    this.current,
    this.previous,
  });

  static const FeesTrend none = FeesTrend();

  bool get hasPercent => percent != null;

  @override
  List<Object?> get props => [percent, unavailableReason, current, previous];
}
