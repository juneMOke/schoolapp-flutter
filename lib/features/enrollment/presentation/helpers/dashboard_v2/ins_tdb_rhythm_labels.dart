import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots du rythme (§7) : périodes, sous-titre, tranches, infobulles.
abstract final class InsTdbRhythmLabels {
  static String period(RhythmPeriodKind kind, AppLocalizations l10n) =>
      switch (kind) {
        RhythmPeriodKind.today => l10n.insTdbPeriodToday,
        RhythmPeriodKind.week => l10n.insTdbPeriodWeek,
        RhythmPeriodKind.month => l10n.insTdbPeriodMonth,
        RhythmPeriodKind.opening => l10n.insTdbPeriodOpening,
        RhythmPeriodKind.custom => l10n.insTdbPeriodCustom,
      };

  static DateTime? _day(String raw) => DateTime.tryParse(raw);

  static String weekdayShort(int weekday, AppLocalizations l10n) =>
      switch (weekday) {
        DateTime.monday => l10n.insTdbDayMon,
        DateTime.tuesday => l10n.insTdbDayTue,
        DateTime.wednesday => l10n.insTdbDayWed,
        DateTime.thursday => l10n.insTdbDayThu,
        DateTime.friday => l10n.insTdbDayFri,
        DateTime.saturday => l10n.insTdbDaySat,
        _ => l10n.insTdbDaySun,
      };

  static String weekdayLong(int weekday, AppLocalizations l10n) =>
      switch (weekday) {
        DateTime.monday => l10n.insTdbDayLongMon,
        DateTime.tuesday => l10n.insTdbDayLongTue,
        DateTime.wednesday => l10n.insTdbDayLongWed,
        DateTime.thursday => l10n.insTdbDayLongThu,
        DateTime.friday => l10n.insTdbDayLongFri,
        DateTime.saturday => l10n.insTdbDayLongSat,
        _ => l10n.insTdbDayLongSun,
      };

  /// « Heure par heure, samedi 5 septembre 2026 » · « Jour par jour, du
  /// 31/08/2026 au 05/09/2026 · aujourd’hui en relief » · « Semaine par
  /// semaine depuis le … · semaine en cours en relief ».
  static String subtitle(EnrollmentRhythm r, AppLocalizations l10n) {
    final from = _day(r.from);
    final relief = r.currentIndex != null;
    switch (r.granularity) {
      case RhythmGranularity.hour:
        final day = from == null
            ? r.from
            : l10n.insTdbLongDayWithWeekday(
                weekdayLong(from.weekday, l10n),
                formatLongDay(from, l10n),
              );
        return l10n.insTdbRhythmHourly(day);
      case RhythmGranularity.day:
        final text = l10n.insTdbRhythmDaily(
          formatIsoDay(r.from),
          formatIsoDay(r.to),
        );
        return relief ? l10n.insTdbRhythmTodayRelief(text) : text;
      case RhythmGranularity.week:
        final text = l10n.insTdbRhythmWeekly(
          from == null ? r.from : formatLongDay(from, l10n),
        );
        return relief ? l10n.insTdbRhythmWeekRelief(text) : text;
    }
  }

  /// Le libellé d'une tranche sous l'axe : « 7h », « lun 31 », « 31 »,
  /// « Sem. 3 » (maquette). Le jour de la semaine seulement pour une semaine ;
  /// une semaine se numérote depuis le début de la période, sa date passe
  /// dans l'infobulle (« Sem. 01/08 » sous vingt semaines ne se lisait pas).
  static String slot(
    RhythmBucket b,
    EnrollmentRhythm r,
    AppLocalizations l10n,
  ) {
    final start = DateTime.tryParse(b.start);
    switch (r.granularity) {
      case RhythmGranularity.hour:
        final hour = start?.hour ?? int.tryParse(b.key.split('T').last) ?? 0;
        return l10n.insTdbHourLabel(hour);
      case RhythmGranularity.day:
        if (start == null) return b.key;
        return r.buckets.length <= DateTime.daysPerWeek
            ? l10n.insTdbDayLabel(weekdayShort(start.weekday, l10n), start.day)
            : '${start.day}';
      case RhythmGranularity.week:
        return l10n.insTdbWeekLabel(_weekNumber(b, r));
    }
  }

  static int _weekNumber(RhythmBucket b, EnrollmentRhythm r) =>
      r.buckets.indexOf(b) + 1;

  static String _tipHead(
    RhythmBucket b,
    EnrollmentRhythm r,
    AppLocalizations l10n,
  ) {
    final start = DateTime.tryParse(b.start);
    if (r.granularity != RhythmGranularity.week || start == null) {
      return slot(b, r, l10n);
    }
    String two(int v) => v.toString().padLeft(2, '0');
    return l10n.insTdbWeekTip(
      _weekNumber(b, r),
      '${two(start.day)}/${two(start.month)}',
    );
  }

  static List<String> tooltip(
    RhythmBucket b,
    EnrollmentRhythm r,
    AppLocalizations l10n,
  ) => [
    _tipHead(b, r, l10n),
    l10n.insTdbTipNew(formatCount(b.enrolled.newStudents)),
    l10n.insTdbTipFormer(formatCount(b.enrolled.formerStudents)),
    l10n.insTdbTipHeadcount(formatCount(b.headcountAtEnd)),
  ];

  /// L'heure du guichet en `today`, la date sinon (contrat §3).
  static String when(
    LatestEnrollment e,
    EnrollmentRhythm r,
    AppLocalizations l10n,
  ) {
    final at = e.recordedAt;
    if (r.granularity == RhythmGranularity.hour && at != null) {
      final wall = SchoolTime.wallClock(at);
      return l10n.insTdbTimeLabel(
        '${wall.hour}',
        wall.minute.toString().padLeft(2, '0'),
      );
    }
    final day = DateTime.tryParse(e.enrollmentDate);
    if (day == null) return e.enrollmentDate;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(day.day)}/${two(day.month)}';
  }
}
