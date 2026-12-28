import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La traçabilité d'un emploi du temps (EDT-D3), à l'heure de l'école :
/// « Publié le 2 mars 2026 · 09:14 par Mme Mavinga (CP) » ; en brouillon,
/// « Brouillon en cours · la version publiée reste en vigueur · modifié hier ·
/// 16:40 » ou « Brouillon jamais publié · modifié … ».
class TimetableTrace {
  const TimetableTrace._();

  static String of(
    BuildContext context,
    ClassTimetableHeader? header, {
    required bool draft,
    DateTime? now,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final instant = now ?? DateTime.now();
    if (draft) {
      final at = header?.draftUpdatedAt;
      return [
        header?.isPublished ?? false ? l10n.agdTtDraftKept : l10n.agdTtDraftNew,
        if (at != null) l10n.agdTtModified(_when(context, at, instant)),
      ].join(' · ');
    }
    if (!(header?.isPublished ?? false)) return l10n.agdTtNone;
    final at = header?.publishedAt;
    // Une version publiée dont la date n'est pas connue de l'appareil : on ne
    // dit que ce qui est vrai.
    if (at == null) return l10n.classTimetablePublished;
    final published = _published(context, at, instant);
    final name = header?.publishedBy?.name?.trim() ?? '';
    final role = l10n.agdTtRoleShort(header?.publishedBy?.role ?? '');
    final author = [
      if (name.isNotEmpty) name,
      if (role.isNotEmpty) name.isEmpty ? role : '($role)',
    ].join(' ');
    return author.isEmpty
        ? published
        : l10n.agdTtPublishedBy(published, author);
  }

  /// « Publié aujourd'hui à 02:15 », « Publié le 2 mars 2026 · 09:14 ».
  static String _published(BuildContext context, DateTime at, DateTime now) {
    final l10n = AppLocalizations.of(context)!;
    final wall = SchoolTime.wallClock(at);
    return _daysAgo(wall, now) == 0
        ? l10n.agdTtPublishedToday(_time(wall))
        : l10n.agdTtPublishedDate('${_date(context, wall)} · ${_time(wall)}');
  }

  /// « à l'instant », « aujourd'hui · 16:40 », « hier · 16:40 », « le 2 mars
  /// 2026 · 16:40 ».
  static String _when(BuildContext context, DateTime at, DateTime now) {
    final l10n = AppLocalizations.of(context)!;
    final wall = SchoolTime.wallClock(at);
    if (now.difference(at).inMinutes.abs() < 1) {
      return l10n.classTimetableWhenJustNow;
    }
    return switch (_daysAgo(wall, now)) {
      0 => l10n.classTimetableWhenToday(_time(wall)),
      1 => l10n.classTimetableWhenYesterday(_time(wall)),
      _ => l10n.classTimetableWhenOn(_date(context, wall), _time(wall)),
    };
  }

  static int _daysAgo(DateTime wall, DateTime now) {
    final today = SchoolTime.wallClock(now);
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(wall.year, wall.month, wall.day)).inDays;
  }

  static String _date(BuildContext context, DateTime wall) =>
      '${TimetableDates.day(context, wall)} ${wall.year}';

  static String _time(DateTime wall) =>
      TimetableDates.clock(wall.hour * 60 + wall.minute);
}
