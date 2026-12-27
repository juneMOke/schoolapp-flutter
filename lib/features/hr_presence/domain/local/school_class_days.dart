import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';

/// Les jours de classe de l'école : du lundi au vendredi, dans une de ses
/// années scolaires, hors jours fermés du calendrier **publié** (fériés et
/// vacances de portée « l'école »). La même règle que `SchoolDays` du serveur.
///
/// Ne sert pas au diviseur de la paie : J reste les lundis à vendredis du mois
/// civil (`PayrollWorkingDays`).
class SchoolClassDays {
  final List<SchoolYearBounds> years;

  /// Les jours fermés connus, `YYYY-MM-DD` ; vide sans calendrier publié.
  final Set<String> closedDays;

  /// Aujourd'hui, au jour civil de l'école.
  final String today;

  const SchoolClassDays({
    required this.years,
    required this.closedDays,
    required this.today,
  });

  bool _inAYear(String day) => years.any((year) => year.contains(day));

  bool isClassDay(String day) =>
      SchoolDayCalendar.isWeekday(day) &&
      _inAYear(day) &&
      !closedDays.contains(day);

  /// Les jours de classe de la fenêtre, à venir compris.
  List<String> between(String from, String to) => [
    for (
      var day = from;
      day.compareTo(to) <= 0;
      day = SchoolDayCalendar.addDays(day, 1)
    )
      if (isClassDay(day)) day,
  ];

  /// Ceux déjà arrivés : les seuls qui se comptent.
  List<String> heldBetween(String from, String to) =>
      between(from, to.compareTo(today) > 0 ? today : to);

  List<String> of(String month) =>
      between(SchoolDayCalendar.firstOf(month), lastDayOf(month));

  List<String> heldIn(String month) =>
      heldBetween(SchoolDayCalendar.firstOf(month), lastDayOf(month));

  /// Le premier jour où [month] se clôt : son dernier jour de **classe** (U4),
  /// à défaut son dernier jour civil ; `null` hors de toute année scolaire.
  String? closableFrom(String month) {
    final days = of(month);
    if (days.isNotEmpty) return days.last;
    final inAYear = SchoolDayCalendar.daysOf(month).any(_inAYear);
    return inAYear ? lastDayOf(month) : null;
  }

  static String lastDayOf(String month) => SchoolDayCalendar.daysOf(month).last;

  /// Le lundi de la semaine de [day].
  static String weekStartOf(String day) =>
      SchoolDayCalendar.addDays(day, 1 - SchoolDayCalendar.weekdayOf(day));
}
