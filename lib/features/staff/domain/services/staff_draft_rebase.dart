import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';

/// Reporte une saisie sur la fiche telle qu'elle est **maintenant** : un autre
/// poste a pu la corriger depuis l'ouverture de la modification, et une fiche
/// part toujours en entier.
abstract final class StaffDraftRebase {
  /// [fresh], avec ce que [mine] a changé depuis [opening].
  ///
  /// L'adresse va d'un bloc, comme la catégorie et sa fonction : la moitié
  /// d'un poste et la moitié de l'autre ne diraient rien de vrai.
  static StaffMemberDraft onto(
    StaffMemberDraft fresh, {
    required StaffMemberDraft opening,
    required StaffMemberDraft mine,
  }) {
    bool moved(List<Object?> Function(StaffMemberDraft) of) =>
        _Values(of(mine)) != _Values(of(opening));
    T pick<T>(T Function(StaffMemberDraft) of) =>
        moved((d) => [of(d)]) ? of(mine) : of(fresh);

    final address =
        moved((d) => [d.city, d.district, d.municipality, d.neighborhood])
        ? mine
        : fresh;
    final job = moved((d) => [d.category, d.jobTitle]) ? mine : fresh;
    return StaffMemberDraft(
      id: mine.id,
      lastName: pick((d) => d.lastName),
      middleName: pick((d) => d.middleName),
      firstName: pick((d) => d.firstName),
      sex: pick((d) => d.sex),
      birthDate: pick((d) => d.birthDate),
      entryDate: pick((d) => d.entryDate),
      phone: pick((d) => d.phone),
      email: pick((d) => d.email),
      city: address.city,
      district: address.district,
      municipality: address.municipality,
      neighborhood: address.neighborhood,
      address: pick((d) => d.address),
      category: job.category,
      jobTitle: job.jobTitle,
      grade: pick((d) => d.grade),
      // Les matières n'appartiennent qu'à un enseignant.
      branches: job.isTeacher ? pick((d) => d.branches) : const [],
      diplomas: pick((d) => d.diplomas),
    );
  }
}

/// Des valeurs comparées par leur contenu, listes comprises.
class _Values extends Equatable {
  @override
  final List<Object?> props;

  const _Values(this.props);
}
