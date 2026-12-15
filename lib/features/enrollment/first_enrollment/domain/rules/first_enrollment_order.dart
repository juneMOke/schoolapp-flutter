import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';

/// Les tris (R8, contrat §2.4), appliqués à toute l'année **avant** la
/// pagination.
abstract final class FirstEnrollmentOrder {
  static int Function(FirstEnrollmentRow, FirstEnrollmentRow) of(
    FirstEnrollmentSort sort,
  ) => switch (sort) {
    FirstEnrollmentSort.newest => _newest,
    FirstEnrollmentSort.matricule => (a, b) => _chain(_matricule(a, b), a, b),
    FirstEnrollmentSort.name => _name,
    FirstEnrollmentSort.classroom => (a, b) => _chain(_classroom(a, b), a, b),
    FirstEnrollmentSort.outstanding => (a, b) => _chain(
      _outstanding(a, b),
      a,
      b,
    ),
  };

  static int _chain(int first, FirstEnrollmentRow a, FirstEnrollmentRow b) =>
      first != 0 ? first : _name(a, b);

  /// Le jour d'inscription — pour un brouillon, celui où il a été commencé
  /// (img18 : un brouillon du jour parmi les inscrits du jour) ; puis
  /// l'instant du guichet ou du début (nuls en dernier), l'id d'inscription.
  static int _newest(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    final date = _day(b).compareTo(_day(a));
    if (date != 0) return date;
    final at = _descNullsLast(_instant(a), _instant(b));
    if (at != 0) return at;
    return a.enrollmentId.compareTo(b.enrollmentId);
  }

  static String _day(FirstEnrollmentRow r) {
    final started = r.draftStartedAt;
    if (!r.isDraft || started == null) return r.enrollmentDate;
    final d = SchoolTime.wallClock(started);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static DateTime? _instant(FirstEnrollmentRow r) =>
      r.isDraft ? r.draftStartedAt : r.recordedAt;

  static int _descNullsLast(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  /// Nom, post-nom, prénom pliés, puis l'id de l'élève.
  static int _name(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    for (final pair in [
      (a.lastName, b.lastName),
      (a.surname, b.surname),
      (a.firstName, b.firstName),
    ]) {
      final c = FirstEnrollmentText.compare(pair.$1, pair.$2);
      if (c != 0) return c;
    }
    return a.studentId.compareTo(b.studentId);
  }

  /// Le matricule classique comparé comme une chaîne (CODE-2026-000137,
  /// séquence complétée de zéros), sans matricule en dernier : l'ordre du
  /// serveur pour l'export (contrat §2.4).
  static int _matricule(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    final ka = a.classicMatricule;
    final kb = b.classicMatricule;
    if (ka == null && kb == null) return 0;
    if (ka == null) return 1;
    if (kb == null) return -1;
    return ka.compareTo(kb);
  }

  /// Cycle, niveau, classe (nom plié) ; sans niveau en dernier, un
  /// non-affecté en dernier dans son niveau.
  static int _classroom(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    final byLevel = level(a, b);
    if (byLevel != 0) return byLevel;
    final ca = a.classroomName, cb = b.classroomName;
    if ((ca == null) != (cb == null)) return ca == null ? 1 : -1;
    return FirstEnrollmentText.compare(ca, cb);
  }

  /// Le rang du niveau, comme le serveur le calcule : cycle, rang du niveau,
  /// puis son nom plié et son id — deux options d'une même année ne se
  /// mêlent pas. Sans niveau en dernier.
  static int level(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    if ((a.levelId == null) != (b.levelId == null)) {
      return a.levelId == null ? 1 : -1;
    }
    final cycle = a.cycleOrder.compareTo(b.cycleOrder);
    if (cycle != 0) return cycle;
    final order = a.levelOrder.compareTo(b.levelOrder);
    if (order != 0) return order;
    final name = FirstEnrollmentText.compare(a.levelName, b.levelName);
    if (name != 0) return name;
    return (a.levelId ?? '').compareTo(b.levelId ?? '');
  }

  /// Le reste de l'année en USD, puis en CDF, du plus élevé au plus bas.
  static int _outstanding(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    for (final currency in const ['USD', 'CDF']) {
      final c = b.fees
          .remainingIn(currency)
          .compareTo(a.fees.remainingIn(currency));
      if (c != 0) return c;
    }
    return 0;
  }
}
