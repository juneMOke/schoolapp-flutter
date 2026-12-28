import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/relationship_label.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class GuardianFieldsGrid extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController surnameController;

  /// Bloc « Téléphones n sur 3 » (`GuardianPhonesField`).
  final Widget phonesField;
  final TextEditingController emailController;
  final RelationshipType selectedRelationshipType;
  final ValueChanged<RelationshipType> onRelationshipTypeChanged;
  final bool isEditable;
  final bool isPrimary;
  final ValueChanged<bool?>? onPrimaryChanged;

  /// Tuteur à appeler en urgence pour CET élève. Au plus un par élève :
  /// l'exclusivité est tenue par l'étape, qui connaît toutes les cartes — une
  /// case ne sait rien de ses voisines.
  final bool isEmergencyContact;
  final ValueChanged<bool?>? onEmergencyContactChanged;

  /// true si ce tuteur a été rattaché via "Rechercher un parent" cette
  /// session : verrouille les champs d'IDENTITÉ (nom/postnom/prénom/
  /// téléphone/email) en lecture seule PLEINE COULEUR (pas grisé — convention
  /// projet), pour éviter d'éditer par erreur une fiche parent existante,
  /// potentiellement partagée avec d'autres élèves. Le lien de parenté et le
  /// statut "principal" restent éditables (propres à CET élève).
  final bool identityReadOnly;

  /// E-mail et lien de parenté avant les téléphones, sans filet (assistant
  /// v2.2). Faux par défaut.
  final bool phonesLast;

  const GuardianFieldsGrid({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.surnameController,
    required this.phonesField,
    required this.emailController,
    required this.selectedRelationshipType,
    required this.onRelationshipTypeChanged,
    this.isEditable = true,
    this.isPrimary = false,
    this.onPrimaryChanged,
    this.isEmergencyContact = false,
    this.onEmergencyContactChanged,
    this.identityReadOnly = false,
    this.phonesLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // L'étape entière est « facultative » dans l'assistant : pas de rappel
    // sur chaque champ.
    String opt(String label) =>
        phonesLast ? label : l10n.optionalFieldLabel(label);

    return WizardFieldsGrid(
      fields: [
        if (identityReadOnly)
          WizardGridField(
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.guardianSearchIdentityLockedHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            fullWidth: true,
          ),
        // R33 : Nom · Post-nom · Prénom, à la saisie aussi.
        WizardGridField(
          EteeloTextInput(
            label: l10n.lastName,
            capitalization: EteeloTextCapitalization.upper,
            controller: lastNameController,
            placeholder: phonesLast ? l10n.asstPlaceholderLastName : null,
            required: true,
            readOnly: !isEditable || identityReadOnly,
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: opt(l10n.surname),
            capitalization: EteeloTextCapitalization.upper,
            controller: surnameController,
            placeholder: phonesLast ? l10n.asstPlaceholderSurname : null,
            readOnly: !isEditable || identityReadOnly,
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            // Facultatif (recette 2026-12-01), comme celui de l'élève.
            label: opt(l10n.firstName),
            capitalization: EteeloTextCapitalization.upper,
            controller: firstNameController,
            placeholder: phonesLast ? l10n.guardianFirstNameExample : null,
            readOnly: !isEditable || identityReadOnly,
          ),
        ),
        // R11 : jusqu'à trois numéros, dont un principal (bloc dédié).
        if (!phonesLast) WizardGridField(phonesField, fullWidth: true),
        WizardGridField(
          EteeloTextInput(
            label: phonesLast ? l10n.guardianEmailShort : l10n.emailLabel,
            controller: emailController,
            keyboardType: EteeloTextInputType.email,
            readOnly: !isEditable || identityReadOnly,
            placeholder: phonesLast
                ? l10n.guardianEmailExample
                : l10n.emailLabelHelp,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          ),
        ),
        if (!phonesLast)
          WizardGridField(
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.border.withValues(alpha: 0.7),
            ),
            fullWidth: true,
          ),
        WizardGridField(
          EteeloSelectInput<RelationshipType>(
            label: phonesLast
                ? l10n.guardianKinship
                : l10n.guardianRelationshipLabel,
            required: true,
            enabled: isEditable,
            readOnly: !isEditable,
            value: selectedRelationshipType,
            placeholder: l10n.guardianRelationshipLabel,
            items: RelationshipType.values
                .map(
                  (type) => EteeloSelectItem<RelationshipType>(
                    value: type,
                    label: relationshipLabel(l10n, type),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value == null) return;
              onRelationshipTypeChanged(value);
            },
          ),
        ),
        if (phonesLast) WizardGridField(phonesField, fullWidth: true),
        WizardGridField(
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.guardianMarkAsPrimary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Checkbox(
                value: isPrimary,
                onChanged: isEditable ? onPrimaryChanged : null,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
        // Contact d'urgence — DÉSÉLECTIONNABLE, contrairement au tuteur
        // principal : « aucun contact désigné » est un état légitime du
        // dossier, et le serveur distingue « retirer » de « ne rien dire ».
        WizardGridField(
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.guardianEmergencyContactLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      l10n.guardianEmergencyContactHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // **Pas de filtre `isEditable` ici**, contrairement au tuteur
              // principal : la désignation reste ouverte sur un dossier en
              // consultation, où elle part par le chemin online. C'est
              // l'appelant qui décide, en fournissant — ou non — le callback ;
              // deux conditions concurrentes finiraient par diverger.
              //
              // Masquée sans la permission d'écriture (un CTA absent dit « pas
              // vous »), gelée en session lecture seule (un CTA estompé dit
              // « pas maintenant ») : deux causes, deux formes.
              PermissionGate(
                requires: const [Perm.studentWrite],
                child: SessionWriteGate(
                  child: Checkbox(
                    value: isEmergencyContact,
                    onChanged: onEmergencyContactChanged,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
