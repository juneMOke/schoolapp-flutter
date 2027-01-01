import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';

/// Les cinq périodes du tableau de bord Finances (R2). « Année scolaire »
/// part de l'ouverture de la première caisse de l'année : c'est le serveur
/// qui la connaît (`period=schoolYear`, contrat §3.2).
enum FinDashPeriod {
  today('day'),
  week('week'),
  month('month'),
  schoolYear('schoolYear'),
  custom('custom');

  const FinDashPeriod(this.apiValue);

  /// Valeur du paramètre `period`, et de l'adresse.
  final String apiValue;

  static FinDashPeriod? fromApi(String? value) {
    for (final p in values) {
      if (p.apiValue == value) return p;
    }
    return null;
  }
}

/// Une fenêtre **valide par construction** : `from` / `to` n'existent que
/// pour [FinDashPeriod.custom], bornes incluses, dans l'ordre.
class FinDashWindow extends Equatable {
  final FinDashPeriod period;
  final DateTime? from;
  final DateTime? to;

  const FinDashWindow._(this.period, [this.from, this.to]);

  const FinDashWindow.of(this.period)
    : assert(period != FinDashPeriod.custom),
      from = null,
      to = null;

  /// La période par défaut de l'écran (R2).
  static const FinDashWindow schoolYear = FinDashWindow._(
    FinDashPeriod.schoolYear,
  );

  /// Une fenêtre libre ; des bornes inversées sont remises dans l'ordre.
  factory FinDashWindow.custom(DateTime from, DateTime to) {
    var a = DateTime(from.year, from.month, from.day);
    var b = DateTime(to.year, to.month, to.day);
    if (a.isAfter(b)) (a, b) = (b, a);
    return FinDashWindow._(FinDashPeriod.custom, a, b);
  }

  /// Un seul jour : la barre d'un rythme par jour (I4), `from = to`.
  factory FinDashWindow.day(DateTime day) => FinDashWindow.custom(day, day);

  bool get isCustom => period == FinDashPeriod.custom;

  /// Le nombre de jours d'une fenêtre libre, `null` sinon.
  int? get dayCount =>
      isCustom ? DashboardWindow(from: from!, to: to!).dayCount : null;

  /// `2026-09-05`.
  static String isoDay(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Les paramètres du fil — tableau de bord, journal et exports.
  Map<String, dynamic> toQuery() => {
    'period': period.apiValue,
    if (isCustom) 'from': isoDay(from!),
    if (isCustom) 'to': isoDay(to!),
  };

  @override
  List<Object?> get props => [period, from, to];
}
