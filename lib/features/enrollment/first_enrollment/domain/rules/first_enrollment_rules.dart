import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';

/// Les règles de la liste (R1-R7, contrat §2), les mêmes que celles de
/// l'export du serveur : périmètre, listes, critères.
abstract final class FirstEnrollmentRules {
  static const String reenrollmentModule = 'REENROLLMENT_MODULE';

  /// R1 (contrat §2.1) : une école qui suit ses anciens élèves par le module
  /// Réinscription ne voit ici que les nouveaux — ceux sans inscription
  /// confirmée l'année d'avant, quel que soit le type du dossier. Sinon, tout
  /// ce qui est inscrit.
  static bool inPerimeter(FirstEnrollmentRow row, String? formerSource) =>
      formerSource != reenrollmentModule || !row.inPreviousYearCohort;

  /// R4 : la ligne appartient-elle à [list] (et au motif [missing] pour
  /// « Dossiers à compléter ») ?
  static bool inList(
    FirstEnrollmentRow row,
    FirstEnrollmentList list, {
    DossierGap? missing,
  }) => switch (list) {
    FirstEnrollmentList.all => true,
    FirstEnrollmentList.drafts => row.state == DossierState.draft,
    FirstEnrollmentList.complete => row.state == DossierState.complete,
    FirstEnrollmentList.incomplete =>
      row.state == DossierState.incomplete &&
          (missing == null || row.gaps.contains(missing)),
    FirstEnrollmentList.withoutGuardian => row.isWithoutGuardian,
    FirstEnrollmentList.deactivated => row.state == DossierState.deactivated,
  };

  /// R6 : les critères de la recherche, combinés. [today] est le jour de
  /// Kinshasa (date seule).
  static bool matches(
    FirstEnrollmentRow row,
    FirstEnrollmentQuery query, {
    required DateTime today,
  }) =>
      (query.cycleId == null || row.cycleId == query.cycleId) &&
      (query.levelId == null || row.levelId == query.levelId) &&
      startsAWord(row.lastName, query.lastName) &&
      startsAWord(row.surname, query.surname) &&
      startsAWord(row.firstName, query.firstName) &&
      _matriculeContains(row, query.matricule) &&
      enrolledWithin(row.enrollmentDate, query.period, today: today);

  /// Le texte saisi commence un mot du champ, accents et casse ignorés.
  /// Saisie vide : tout passe.
  static bool startsAWord(String field, String term) {
    final t = SearchNormalizationHelper.normalize(term.trim());
    if (t.isEmpty) return true;
    final f = SearchNormalizationHelper.normalize(field);
    if (f.startsWith(t)) return true;
    return f.contains(' $t') || f.contains('-$t') || f.contains("'$t");
  }

  static bool _matriculeContains(FirstEnrollmentRow row, String term) {
    final t = term.trim().toUpperCase();
    if (t.isEmpty) return true;
    return (row.classicMatricule?.toUpperCase().contains(t) ?? false) ||
        (row.annualMatricule?.toUpperCase().contains(t) ?? false);
  }

  /// « Inscrits » (avenant du contrat §2.3) : aujourd'hui ; cette semaine =
  /// du lundi à aujourd'hui ; l'année = aucune borne.
  static bool enrolledWithin(
    String enrollmentDate,
    EnrolledPeriod period, {
    required DateTime today,
  }) {
    if (period == EnrolledPeriod.year) return true;
    final day = DateTime.tryParse(enrollmentDate);
    if (day == null) return false;
    final d = DateTime.utc(day.year, day.month, day.day);
    final t = DateTime.utc(today.year, today.month, today.day);
    if (period == EnrolledPeriod.day) return d == t;
    final monday = t.subtract(Duration(days: t.weekday - DateTime.monday));
    return !d.isBefore(monday) && !d.isAfter(t);
  }

  static final RegExp _classic = RegExp(r'^[A-Z0-9]+-\d{4}-\d{6}$');
  static final RegExp _annual = RegExp(r'^[A-Z0-9]+-[A-Z0-9-]+-\d{6}$');

  /// R7 : un matricule complet lance la recherche sans « Rechercher ».
  static bool isCompleteMatricule(String text) {
    final t = text.trim().toUpperCase();
    return _classic.hasMatch(t) || _annual.hasMatch(t);
  }
}
