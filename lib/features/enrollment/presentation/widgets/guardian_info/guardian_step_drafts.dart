import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La saisie de l'étape Tuteurs à l'instant où l'hôte enregistre (dossier
/// v2) : valide ou non, touchée ou non, et ses tuteurs.
class GuardianStepSnapshot {
  final bool valid;

  /// Un champ, la désignation, le tuteur principal ou la composition (carte
  /// ajoutée, rattachée, retirée) a changé depuis l'ouverture.
  final bool touched;
  final List<ConfirmParentDraft> drafts;

  const GuardianStepSnapshot({
    required this.valid,
    required this.touched,
    required this.drafts,
  });
}

/// Ce que l'étape Tuteurs reproche à sa saisie quand « Enregistrer » est
/// pressé sur une étape invalide. Sorti de l'étape : pur, sans état.
List<String> guardianValidationErrors(
  AppLocalizations l10n, {
  required List<ParentSummary> parents,
  required Map<String, ParentItemValue> values,
  required String? primaryParentId,
}) {
  final errors = <String>[];
  for (var i = 0; i < parents.length; i++) {
    final parent = parents[i];
    final value = values[parent.id];
    if (value == null) continue;
    final prefix = 'Gardien ${i + 1}: ';
    if (value.lastName.trim().isEmpty) {
      errors.add('$prefix${l10n.requiredFieldError(l10n.lastName)}');
    }
    // Le téléphone VIDE ne se reproche plus (V117) : ne rien mettre est une
    // décision. Seul un numéro entamé et incomplet reste une faute de frappe.
    final phones = [
      (value.phoneNumber, parent.phoneNumber),
      for (final phone in value.secondaryPhones)
        (phone, parent.secondaryPhones.contains(phone) ? phone : null),
    ];
    for (final (phone, inherited) in phones) {
      if (ParentItemValue.isPhoneAcceptable(phone, initialPhone: inherited)) {
        continue;
      }
      final country = PhoneCountry.ofE164(
        PhoneNumberFormat.canonicalE164(phone),
      );
      errors.add(
        prefix +
            (country == null
                ? l10n.phoneNumberForeignInvalid
                : l10n.phoneNumberIncomplete(country.nationalLength)),
      );
    }
    if (value.email.trim().isNotEmpty &&
        !ParentItemValue.isEmailValid(value.email)) {
      errors.add('$prefix${l10n.pleaseEnterValidEmail}');
    }
  }
  if (parents.isNotEmpty &&
      (primaryParentId == null ||
          !parents.any((parent) => parent.id == primaryParentId))) {
    errors.add(l10n.guardianPrimaryRequiredHint);
  }
  return errors;
}

/// Les tuteurs saisis, prêts pour le brouillon local (sémantique « remplace
/// l'ensemble »).
///
/// Exclut les tuteurs incomplets (une carte vide jamais remplie) des
/// écritures déclenchées SANS passer par la garde de validité — rattachement
/// et suppression, qui sauvegardent aussitôt. Sans ce filtre, une ligne vide
/// atteindrait la garde d'unicité téléphone.
List<ConfirmParentDraft> confirmParentDraftsOf({
  required List<ParentSummary> parents,
  required Map<String, ParentItemValue> values,
  required Set<String> linkedFromSearch,
  required String? primaryParentId,
  required bool emergencyContactTouched,
  required String? emergencyContactParentId,
}) => [
  for (final parent in parents)
    if (values[parent.id] case final value? when value.isValid)
      ConfirmParentDraft(
        id: parent.id,
        isLinkedToExisting: linkedFromSearch.contains(parent.id),
        firstName: value.firstName.trim(),
        lastName: value.lastName.trim(),
        surname: value.surname.trim().isEmpty ? null : value.surname.trim(),
        // `null` et non `''` : la base et le fil ne connaissent que
        // l'absence ; un `''` ferait se reconnaître entre eux tous les
        // tuteurs sans numéro.
        phoneNumber: value.phoneNumber.trim().isEmpty
            ? null
            : value.phoneNumber.trim(),
        email: value.email.trim().isEmpty
            ? null
            : value.email.trim().toLowerCase(),
        relationshipType: value.relationshipType.name.toUpperCase(),
        // **Tri-état.** Tant que l'écran n'a pas touché à la désignation, il
        // n'en dit rien — `null`, pas `false` : un `false` projeté partout
        // retirerait une désignation faite depuis un autre poste.
        emergencyContact: emergencyContactTouched
            ? parent.id == emergencyContactParentId
            : null,
        // R11 : jusqu'à deux numéros de plus que le principal.
        secondaryPhones: value.filledSecondaryPhones,
        // Le tuteur principal est dit pour chaque carte : l'écran montre
        // toujours lequel l'est.
        primaryGuardian: parent.id == primaryParentId,
      ),
];
