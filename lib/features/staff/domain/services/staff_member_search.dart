import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_search_text.dart';

/// La recherche d'un agent, partagée par le fichier du personnel et le
/// Pointage : chaque mot tapé doit se trouver quelque part — nom, post-nom,
/// prénom, matricule (provisoire compris), fonction ou matières —, sans égard à
/// la casse, aux accents ni à la forme de l'apostrophe.
abstract final class StaffMemberSearch {
  static bool matches(StaffMember member, String text) =>
      SearchNormalizationHelper.containsAllWords(
        [
          member.lastName,
          member.middleName,
          member.firstName,
          member.displayNumber,
          member.jobTitle,
          ...member.branches,
        ].nonNulls.map(StaffSearchText.fold),
        StaffSearchText.fold(text),
      );
}
