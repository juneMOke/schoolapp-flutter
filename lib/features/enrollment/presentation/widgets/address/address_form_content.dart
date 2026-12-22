import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

class AddressFormContent extends StatelessWidget {
  final String? cityValue;
  final String? districtValue;
  final String? municipalityValue;
  final String? neighborhoodValue;
  final List<String> cityOptions;
  final List<String> districtOptions;
  final List<String> municipalityOptions;
  final List<String> neighborhoodOptions;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<String?> onDistrictChanged;
  final ValueChanged<String?> onMunicipalityChanged;
  final ValueChanged<String?> onNeighborhoodChanged;
  final String? cityErrorText;
  final String? districtErrorText;
  final String? municipalityErrorText;
  final String? addressErrorText;
  final TextEditingController additionalAddressController;
  final bool showInlineSaveButton;
  final bool isLoading;
  final bool isCatalogLoading;
  final bool canSave;
  final VoidCallback onSave;
  final bool isEditable;

  /// Section déjà marquée « facultatif » (assistant v2.2) : les intitulés
  /// perdent leur « (facultatif) ». Désactivé par défaut.
  final bool plainLabels;

  /// L'invite des listes guide la cascade (« Choisissez d’abord un
  /// district ») au lieu de « Choisir » partout. Désactivé par défaut.
  final bool guided;

  const AddressFormContent({
    super.key,
    required this.cityValue,
    required this.districtValue,
    required this.municipalityValue,
    required this.neighborhoodValue,
    required this.cityOptions,
    required this.districtOptions,
    required this.municipalityOptions,
    required this.neighborhoodOptions,
    required this.onCityChanged,
    required this.onDistrictChanged,
    required this.onMunicipalityChanged,
    required this.onNeighborhoodChanged,
    required this.cityErrorText,
    required this.districtErrorText,
    required this.municipalityErrorText,
    required this.addressErrorText,
    required this.additionalAddressController,
    required this.showInlineSaveButton,
    required this.isLoading,
    required this.isCatalogLoading,
    required this.canSave,
    required this.onSave,
    this.isEditable = true,
    this.plainLabels = false,
    this.guided = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String opt(String label) =>
        plainLabels ? label : l10n.optionalFieldLabel(label);
    final cityHint = cityOptions.isEmpty ? l10n.addressNoCityAvailable : null;
    final districtHint = districtOptions.isEmpty
        ? (cityValue == null
              ? l10n.addressSelectCityFirst
              : l10n.addressNoDistrictAvailable)
        : null;
    final municipalityHint = municipalityOptions.isEmpty
        ? (districtValue == null
              ? l10n.addressSelectDistrictFirst
              : l10n.addressNoMunicipalityAvailable)
        : null;
    final neighborhoodHint = neighborhoodOptions.isEmpty
        ? (municipalityValue == null
              ? l10n.addressSelectMunicipalityFirst
              : l10n.addressNoNeighborhoodAvailable)
        : null;

    // Une liste fermée faute de réponse au-dessus dit laquelle ; un
    // « Inconnu » au-dessus n'appelle plus rien : invite neutre.
    String? prompt(String? parent, String first, String choose) => !guided
        ? null
        : parent == null
        ? first
        : AddressUnknown.matches(parent)
        ? null
        : choose;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WizardFieldsGrid(
          // Groupement deux à deux (Ville–District, Commune–Quartier) même sur
          // grand écran.
          maxColumns: 2,
          fields: [
            WizardGridField(
              _AddressSelectField(
                label: opt(l10n.city),
                unknownLabel: l10n.addressUnknownFeminine,
                options: cityOptions,
                value: cityValue,
                errorText: cityErrorText,
                enabled: isEditable && !isCatalogLoading,
                readOnly: !isEditable,
                emptyOptionsHint: cityHint,
                onChanged: onCityChanged,
              ),
            ),
            WizardGridField(
              _AddressSelectField(
                label: opt(l10n.district),
                unknownLabel: l10n.addressUnknownMasculine,
                options: districtOptions,
                value: districtValue,
                errorText: districtErrorText,
                enabled:
                    isEditable &&
                    !isCatalogLoading &&
                    cityValue != null &&
                    !AddressUnknown.matches(cityValue),
                readOnly: !isEditable,
                emptyOptionsHint: districtHint,
                placeholder: prompt(
                  cityValue,
                  l10n.asstAddressCityFirst,
                  l10n.asstAddressChooseDistrict,
                ),
                onChanged: onDistrictChanged,
              ),
            ),
            WizardGridField(
              _AddressSelectField(
                label: opt(l10n.municipality),
                unknownLabel: l10n.addressUnknownFeminine,
                options: municipalityOptions,
                value: municipalityValue,
                errorText: municipalityErrorText,
                enabled:
                    isEditable &&
                    !isCatalogLoading &&
                    districtValue != null &&
                    !AddressUnknown.matches(districtValue),
                readOnly: !isEditable,
                emptyOptionsHint: municipalityHint,
                placeholder: prompt(
                  districtValue,
                  l10n.asstAddressDistrictFirst,
                  l10n.asstAddressChooseMunicipality,
                ),
                onChanged: onMunicipalityChanged,
              ),
            ),
            WizardGridField(
              _AddressSelectField(
                label: opt(l10n.neighborhood),
                unknownLabel: l10n.addressUnknownMasculine,
                options: neighborhoodOptions,
                value: neighborhoodValue,
                errorText: addressErrorText,
                enabled:
                    isEditable &&
                    !isCatalogLoading &&
                    municipalityValue != null &&
                    !AddressUnknown.matches(municipalityValue),
                readOnly: !isEditable,
                emptyOptionsHint: neighborhoodHint,
                placeholder: prompt(
                  municipalityValue,
                  l10n.asstAddressMunicipalityFirst,
                  l10n.asstAddressChooseNeighborhood,
                ),
                onChanged: onNeighborhoodChanged,
              ),
            ),
            WizardGridField(
              // Champ FACULTATIF : ni étoile, ni erreur possible — rien à
              // signaler sur une ligne qu'on peut légitimement laisser vide.
              EteeloTextInput(
                label: opt(l10n.addressComplementary),
                controller: additionalAddressController,
                placeholder: guided
                    ? l10n.asstAddressLinePlaceholder
                    : l10n.addressComplementaryPlaceholder,
                readOnly: !isEditable,
              ),
              fullWidth: true,
            ),
          ],
        ),
        if (isCatalogLoading) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (showInlineSaveButton) ...[
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerRight,
            child: SessionWriteGate(
              child: FilledButton.icon(
                onPressed: (isLoading || !canSave) ? null : onSave,
                icon: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textOnDark,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(isLoading ? l10n.savingAddress : l10n.saveAddress),
                style: FilledButton.styleFrom(
                  backgroundColor: canSave ? AppColors.terreCuite : null,
                  foregroundColor: AppColors.textOnDark,
                  elevation: 0,
                  minimumSize: const Size(164, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Champ de sélection en cascade (Ville → District → Commune → Quartier).
///
/// Reprend exactement le comportement d'AddressDropdownField (valeur résolue,
/// état `enabled`, errorText, indice « aucune option ») sans largeur propre :
/// la largeur est gérée par [WizardFieldsGrid].
class _AddressSelectField extends StatelessWidget {
  final String label;

  /// Libellé de l'option « Inconnu(e) » ([AddressUnknown.value]).
  final String unknownLabel;
  final List<String> options;
  final String? value;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final String? emptyOptionsHint;
  final String? placeholder;
  final ValueChanged<String?> onChanged;

  const _AddressSelectField({
    required this.label,
    required this.unknownLabel,
    required this.options,
    required this.value,
    required this.errorText,
    required this.enabled,
    required this.readOnly,
    required this.emptyOptionsHint,
    this.placeholder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedValue = value != null && options.contains(value)
        ? value
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EteeloSelectInput<String>(
          value: selectedValue,
          label: label,
          // Étape facultative (R2) : aucun astérisque.
          required: false,
          errorText: errorText,
          enabled: enabled && options.isNotEmpty,
          readOnly: readOnly,
          placeholder: placeholder ?? l10n.selectPlaceholderChoose,
          menuMaxHeight: 320,
          items: options
              .map(
                (option) => EteeloSelectItem<String>(
                  value: option,
                  label: AddressUnknown.matches(option) ? unknownLabel : option,
                ),
              )
              .toList(growable: false),
          onChanged: onChanged,
        ),
        if (enabled && options.isEmpty && emptyOptionsHint != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppTheme.textSecondaryColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  emptyOptionsHint!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
