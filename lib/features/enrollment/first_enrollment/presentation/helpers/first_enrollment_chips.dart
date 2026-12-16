import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un critère posé, effaçable (« Critères : », I5) : son libellé et la
/// requête sans lui.
class FeChip {
  final String label;
  final FirstEnrollmentQuery without;

  const FeChip(this.label, this.without);
}

/// Les puces de la requête appliquée, dans l'ordre du formulaire. Le texte
/// saisi mais pas encore lancé n'en a pas.
List<FeChip> firstEnrollmentChips(
  FirstEnrollmentQuery q,
  List<SchoolLevelGroupBundle> groups,
  AppLocalizations l10n,
) {
  // « Cycle Cycle Primaire » : une valeur qui commence déjà par son libellé
  // se montre seule (recette 16/12).
  String chip(String label, String value) =>
      value.toLowerCase().startsWith('${label.toLowerCase()} ')
      ? value
      : l10n.feChip(label, value);
  String? cycleName(String id) =>
      groups.where((g) => g.group.id == id).firstOrNull?.group.name;
  String? levelName(String id) =>
      groups.expand((g) => g.levels).where((l) => l.id == id).firstOrNull?.name;

  final cycleId = q.cycleId;
  final levelId = q.levelId;
  final missing = q.missing;
  return [
    if (cycleId != null)
      FeChip(
        chip(l10n.feCycle, cycleName(cycleId) ?? cycleId),
        q.copyWith(cycleId: null, levelId: null),
      ),
    if (levelId != null)
      FeChip(
        chip(l10n.feLevel, levelName(levelId) ?? levelId),
        q.copyWith(levelId: null),
      ),
    // Effacer la puce Dossier revient à « Tous les élèves » (A2).
    if (q.list != FirstEnrollmentList.all)
      FeChip(
        chip(
          l10n.feDossier,
          [
            FirstEnrollmentListLook.dossierLabel(q.list, l10n),
            if (missing != null)
              FirstEnrollmentListLook.gapLabel(missing, l10n),
          ].join(' · '),
        ),
        q.copyWith(list: FirstEnrollmentList.all, missing: null),
      ),
    if (q.lastName.isNotEmpty)
      FeChip(chip(l10n.feLastName, q.lastName), q.copyWith(lastName: '')),
    if (q.surname.isNotEmpty)
      FeChip(chip(l10n.feSurname, q.surname), q.copyWith(surname: '')),
    if (q.firstName.isNotEmpty)
      FeChip(chip(l10n.feFirstName, q.firstName), q.copyWith(firstName: '')),
    if (q.matricule.isNotEmpty)
      FeChip(chip(l10n.feMatricule, q.matricule), q.copyWith(matricule: '')),
    if (q.period != EnrolledPeriod.year)
      FeChip(
        chip(
          l10n.feEnrolled,
          FirstEnrollmentListLook.periodLabel(q.period, l10n),
        ),
        q.copyWith(period: EnrolledPeriod.year),
      ),
  ];
}

/// « Tout effacer » (I5) : tous les critères, et « Tous les élèves » ; le tri
/// et la vue restent.
FirstEnrollmentQuery clearedQuery(FirstEnrollmentQuery q) =>
    FirstEnrollmentQuery(sort: q.sort, view: q.view);
