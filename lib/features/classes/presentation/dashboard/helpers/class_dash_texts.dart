import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/suspension_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La disposition étroite se décide sur la fenêtre (spec §4.1).
bool classDashNarrow(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

/// Les phrases composées du tableau de bord.
abstract final class ClassDashTexts {
  /// « M. Ilunga Banza » ; `null` quand la classe n'a pas de titulaire.
  static String? teacher(BoardTeacher? teacher, AppLocalizations l10n) {
    if (teacher == null) return null;
    final name = PersonNameFormat.given(
      '${teacher.lastName} ${teacher.surname}'.trim(),
    );
    if (name.isEmpty) return null;
    return switch (teacher.gender) {
      ClassGender.female => l10n.clsDashTeacherMrs(name),
      ClassGender.male => l10n.clsDashTeacherMr(name),
      ClassGender.other => name,
    };
  }

  /// « CTEB7A · M. Ilunga Banza ».
  static String meta(ClassDashRow row, AppLocalizations l10n) =>
      join([row.code, teacher(row.classroom.teacher, l10n)]);

  /// « 22 F · 12 G · 2 inactifs » ; sans inactif, rien de plus.
  static String counts(ClassLoad load, int inactive, AppLocalizations l10n) =>
      join([
        l10n.clsDashGirlsShort(load.girls),
        l10n.clsDashBoysShort(load.boys),
        if (inactive > 0) l10n.clsDashInactiveCount(inactive),
      ]);

  /// « Transfert vers une autre école · depuis le 14 déc. 2026 ».
  static String suspension(BoardSuspension s, AppLocalizations l10n) {
    final reason = s.reason?.label(l10n) ?? l10n.clsDashReasonUnknown;
    final since = s.since;
    return since == null ? reason : l10n.clsDashSince(reason, since);
  }

  /// « 23,0 ».
  static String average(double value, AppLocalizations l10n) =>
      l10n.clsDashDecimal(value);

  static String join(List<String?> parts) =>
      parts.whereType<String>().where((p) => p.isNotEmpty).join(' · ');
}
