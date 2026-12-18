import 'package:school_app_flutter/core/formatters/text_capitalization_formatters.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// Traduit un [DossierEdit] en colonnes, avec la **même normalisation** que
/// l'assistant (`AssistantDraftWriter` et les `saveDraft*` du dépôt) : noms
/// en majuscules, blancs ⇒ `null`, bloc « année précédente » remplacé en
/// entier. Seules les sections listées produisent des colonnes.
abstract final class DossierEditColumns {
  /// Les codes du journal des sections enregistrées (pièces et frais n'y
  /// entrent pas).
  static Set<String> sectionWires(DossierEdit edit) => {
    for (final s in edit.sections) ?s.wire,
  };

  static Map<String, Object?> student(DossierEdit edit) {
    final id = edit.identity;
    final a = edit.address;
    return {
      if (edit.sections.contains(DossierSection.identity)) ...{
        'first_name': toPersonNameCase(id.firstName) ?? '',
        'last_name': toPersonNameCase(id.lastName) ?? '',
        'surname': toPersonNameCase(_blankToNull(id.surname)),
        'gender': id.gender ?? '',
        'date_of_birth': id.dateOfBirth ?? '',
        'birth_place': _blankToNull(id.birthPlace),
        'nationality': _blankToNull(id.nationality),
      },
      if (edit.sections.contains(DossierSection.address)) ...{
        'city': _blankToNull(a.city),
        'district': _blankToNull(a.district),
        'municipality': _blankToNull(a.municipality),
        'neighborhood': _blankToNull(a.neighborhood),
        'address': _blankToNull(a.address),
      },
    };
  }

  static Map<String, Object?> enrollment(DossierEdit edit) {
    final p = edit.previousYear;
    final elsewhere = p.schooling == PreviousSchooling.elsewhere;
    return {
      // « Ancien élève » se saisit avec l'identité.
      if (edit.sections.contains(DossierSection.identity))
        'former_student': edit.identity.formerStudent ? 1 : 0,
      // Q9 : « Première école » vide les sept champs (refus 422 sinon).
      if (edit.sections.contains(DossierSection.schooling)) ...{
        'previous_school_name': elsewhere ? _blankToNull(p.schoolName) : null,
        'previous_academic_year': elsewhere
            ? _blankToNull(p.academicYear)
            : null,
        'previous_school_level_group': elsewhere
            ? _blankToNull(p.levelGroupName)
            : null,
        'previous_school_level': elsewhere ? _blankToNull(p.levelName) : null,
        'previous_school_level_id': elsewhere ? p.levelId : null,
        'previous_rate': elsewhere ? p.rate : null,
        'previous_rank': elsewhere ? p.rank : null,
        'validated_previous_year': elsewhere && p.validated != null
            ? (p.validated! ? 1 : 0)
            : null,
        'first_schooling': p.schooling == PreviousSchooling.firstSchool ? 1 : 0,
      },
    };
  }

  /// Les tuteurs à réécrire, `null` si la section n'est pas enregistrée.
  static List<ParentDraft>? guardians(
    DossierEdit edit, {
    required int nowMs,
    required String Function() newId,
  }) {
    if (!edit.sections.contains(DossierSection.guardians)) return null;
    return [
      for (final p in edit.guardians)
        ParentDraft(
          parent: ParentLocalModel(
            // Sans id, une fiche NEUVE : jamais liée à une fiche existante.
            id: p.id ?? newId(),
            firstName: toPersonNameCase(p.firstName) ?? '',
            lastName: toPersonNameCase(p.lastName) ?? '',
            surname: toPersonNameCase(_blankToNull(p.surname)),
            phoneNumber: p.phoneNumber,
            email: _blankToNull(p.email),
            updatedAt: nowMs,
          ),
          relationshipType: p.relationshipType,
          linkedToExisting: p.id != null && p.isLinkedToExisting,
          emergencyContact: p.emergencyContact,
          secondaryPhones: p.secondaryPhones,
          primaryGuardian: p.primaryGuardian,
        ),
    ];
  }

  /// R-D3 : un numéro de tuteur saisi mais incomplet. `null` si tout va.
  ///
  /// Même règle que le formulaire (`ParentItemValue.isPhoneAcceptable`) : un
  /// numéro HÉRITÉ inchangé de la fiche [stored] passe, même incomplet — sans
  /// quoi un ancien numéro bloquerait tout enregistrement des tuteurs.
  static String? guardianPhoneIssue(
    DossierEdit edit, {
    Iterable<LocalParent> stored = const [],
  }) {
    if (!edit.sections.contains(DossierSection.guardians)) return null;
    final inherited = {
      for (final s in stored)
        s.id: {
          for (final phone in [?s.phoneNumber, ...s.secondaryPhones])
            phone.trim(),
        },
    };
    for (final p in edit.guardians) {
      for (final phone in [?p.phoneNumber, ...p.secondaryPhones]) {
        if (phone.trim().isEmpty) continue;
        if (inherited[p.id]?.contains(phone.trim()) ?? false) continue;
        if (!PhoneNumberFormat.isCompleteE164(phone)) {
          return 'Numéro de tuteur incomplet : $phone';
        }
      }
    }
    return null;
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
