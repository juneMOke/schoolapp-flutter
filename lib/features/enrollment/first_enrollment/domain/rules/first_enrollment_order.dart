import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';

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

  /// Les brouillons d'abord, du plus récent au plus ancien (front seul) ;
  /// puis la date d'inscription, l'instant du guichet (nuls en dernier),
  /// l'id d'inscription.
  static int _newest(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    if (a.isDraft != b.isDraft) return a.isDraft ? -1 : 1;
    if (a.isDraft) {
      final started = _descNullsLast(a.draftStartedAt, b.draftStartedAt);
      if (started != 0) return started;
    }
    final date = b.enrollmentDate.compareTo(a.enrollmentDate);
    if (date != 0) return date;
    final at = _descNullsLast(a.recordedAt, b.recordedAt);
    if (at != 0) return at;
    return a.enrollmentId.compareTo(b.enrollmentId);
  }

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
      final c = SearchNormalizationHelper.normalize(
        pair.$1,
      ).compareTo(SearchNormalizationHelper.normalize(pair.$2));
      if (c != 0) return c;
    }
    return a.studentId.compareTo(b.studentId);
  }

  /// Le matricule classique (code, année, séquence) ; sans matricule en
  /// dernier.
  static int _matricule(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    final ka = _matriculeKey(a.classicMatricule);
    final kb = _matriculeKey(b.classicMatricule);
    if (ka == null && kb == null) return 0;
    if (ka == null) return 1;
    if (kb == null) return -1;
    final code = ka.$1.compareTo(kb.$1);
    if (code != 0) return code;
    final year = ka.$2.compareTo(kb.$2);
    return year != 0 ? year : ka.$3.compareTo(kb.$3);
  }

  static (String, int, int)? _matriculeKey(String? value) {
    if (value == null) return null;
    final parts = value.split('-');
    if (parts.length < 3) return (value, 0, 0);
    return (
      parts.first,
      int.tryParse(parts[parts.length - 2]) ?? 0,
      int.tryParse(parts.last) ?? 0,
    );
  }

  /// Cycle, niveau (rang), classe (nom) ; sans niveau en dernier, un
  /// non-affecté en dernier dans son niveau.
  static int _classroom(FirstEnrollmentRow a, FirstEnrollmentRow b) {
    if ((a.levelId == null) != (b.levelId == null)) {
      return a.levelId == null ? 1 : -1;
    }
    final cycle = a.cycleOrder.compareTo(b.cycleOrder);
    if (cycle != 0) return cycle;
    final level = a.levelOrder.compareTo(b.levelOrder);
    if (level != 0) return level;
    final ca = a.classroomName, cb = b.classroomName;
    if ((ca == null) != (cb == null)) return ca == null ? 1 : -1;
    return (ca ?? '').compareTo(cb ?? '');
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
