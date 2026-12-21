import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_matcher.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity_key.dart';

/// La règle de l'assistant v2.2 (Q21) : même nom, même post-nom, et même
/// prénom **ou** même date de naissance. Les clés sont celles de
/// [EnrollmentIdentityKey] (accents, casse et séparateurs ignorés), la forme
/// que compare le serveur.
///
/// | prénom | date | niveau   |
/// |--------|------|----------|
/// | même   | même | certain  |
/// | —      | même | probable |
/// | même   | —    | possible |
class FamilyNamesDuplicateRule {
  final String _last;
  final String _surname;
  final String _first;
  final String? _date;

  FamilyNamesDuplicateRule(EnrollmentIdentity typed)
    : _last = EnrollmentIdentityKey.of(typed.lastName),
      _surname = EnrollmentIdentityKey.of(typed.surname),
      _first = EnrollmentIdentityKey.of(typed.firstName),
      _date = EnrollmentDuplicateMatcher.dateOnlyOrNull(typed.dateOfBirth);

  /// Nom et post-nom saisis, sinon rien à rapprocher.
  bool get isUsable => _last.isNotEmpty && _surname.isNotEmpty;

  EnrollmentDuplicateLevel? match(EnrollmentIdentity candidate) {
    if (!isUsable) return null;
    if (EnrollmentIdentityKey.of(candidate.lastName) != _last ||
        EnrollmentIdentityKey.of(candidate.surname) != _surname) {
      return null;
    }
    final first = EnrollmentIdentityKey.of(candidate.firstName);
    final sameFirst = _first.isNotEmpty && first == _first;
    final date = EnrollmentDuplicateMatcher.dateOnlyOrNull(
      candidate.dateOfBirth,
    );
    final sameDate = _date != null && date == _date;
    if (sameFirst && sameDate) return EnrollmentDuplicateLevel.certain;
    if (sameDate) return EnrollmentDuplicateLevel.probable;
    if (sameFirst) return EnrollmentDuplicateLevel.possible;
    return null;
  }
}
