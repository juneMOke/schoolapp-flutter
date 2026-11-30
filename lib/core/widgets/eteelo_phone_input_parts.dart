import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pièces internes de [EteeloPhoneInput] : la case indicatif et le filtre de
/// saisie de la partie nationale.

/// Filtre de la partie nationale : chiffres seuls, préfixe du plan national
/// retiré (`0` en RDC ; rien au Congo-Brazzaville, où il fait partie du
/// numéro), longueur bornée par le pays.
///
/// Le `0` doit sauter AVANT le plafond de longueur : sans cela, l'habitude
/// congolaise (`0816939060`) remplirait le champ avec `081693906` — neuf
/// chiffres d'apparence correcte, dernier chiffre refusé en silence, et un
/// message d'erreur qui réclame « 9 chiffres » alors qu'ils sont là.
class NationalNumberInputFormatter extends TextInputFormatter {
  final PhoneCountry country;

  const NationalNumberInputFormatter(this.country);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = PhoneNumberFormat.digitsOnly(newValue.text);
    final trunk = country.trunkPrefix;
    if (trunk != null) {
      while (digits.startsWith(trunk)) {
        digits = digits.substring(trunk.length);
      }
    }
    if (digits.length > country.nationalLength) {
      digits = digits.substring(0, country.nationalLength);
    }
    if (digits == newValue.text) return newValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

/// Filtre du mode « numéro étranger » : la valeur reste entière, on écarte
/// seulement ce qu'un numéro ne peut pas contenir.
class ForeignNumberInputFormatter extends TextInputFormatter {
  const ForeignNumberInputFormatter();

  static final RegExp _allowed = RegExp(r'[^0-9+()\- ]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = newValue.text.replaceAll(_allowed, '');
    if (cleaned == newValue.text) return newValue;
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}

/// Case indicatif : drapeau + code international, séparée du champ par un
/// filet vertical. Non interactive en v1 (le pays n'est pas modifiable) :
/// seul le focus du champ suit le tap, câblé par [EteeloTextInput].
class PhoneDialCodeBox extends StatelessWidget {
  final PhoneCountry country;
  final String? semanticLabel;

  /// Numéro d'un autre pays : l'indicatif vit alors dans le champ lui-même,
  /// la case ne peut plus l'annoncer.
  final bool foreign;

  /// Chevron d'ouverture, quand la case est un sélecteur ([PhoneCountryPicker]).
  final bool showChevron;

  const PhoneDialCodeBox({
    super.key,
    required this.country,
    this.semanticLabel,
    this.foreign = false,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      readOnly: true,
      // Sans libellé de remplacement, on garde la lecture naturelle du
      // contenu : masquer les deux à la fois priverait le champ de tout
      // repère de pays.
      excludeSemantics: semanticLabel != null,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surfaceAlt,
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (foreign)
                const Icon(
                  Icons.public,
                  size: 18,
                  color: AppColors.textSecondary,
                )
              else ...[
                // Le drapeau n'est pas rendu par toutes les plateformes :
                // le code international reste donc toujours lisible.
                Text(
                  country.flagEmoji,
                  style: AppTypography.bodyMedium.copyWith(height: 1.3),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  country.dialCode,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
              if (showChevron) ...[
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.expand_more_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Nom affiché d'un pays du sélecteur. Les noms vivent dans les `.arb` ; un
/// code inconnu retombe sur son code ISO plutôt que sur une chaîne vide.
String phoneCountryName(AppLocalizations l10n, String isoCode) =>
    switch (isoCode) {
      'CD' => l10n.phoneCountryCD,
      'CG' => l10n.phoneCountryCG,
      'AO' => l10n.phoneCountryAO,
      'RW' => l10n.phoneCountryRW,
      'UG' => l10n.phoneCountryUG,
      'ZM' => l10n.phoneCountryZM,
      'BE' => l10n.phoneCountryBE,
      'FR' => l10n.phoneCountryFR,
      _ => isoCode,
    };

/// Choix du sélecteur : un pays, ou « Autre pays » ([country] `null`).
class _CountryChoice {
  final PhoneCountry? country;
  const _CountryChoice(this.country);
}

/// Case indicatif cliquable (O2) : liste des [countries] — drapeau, nom,
/// indicatif — puis « Autre pays » en dernier. [onPicked] reçoit `null` pour
/// « Autre pays ».
class PhoneCountryPicker extends StatelessWidget {
  final List<PhoneCountry> countries;

  /// Pays coché, `null` en saisie libre.
  final PhoneCountry? current;
  final ValueChanged<PhoneCountry?> onPicked;
  final Widget child;

  const PhoneCountryPicker({
    super.key,
    required this.countries,
    required this.current,
    required this.onPicked,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<_CountryChoice>(
      tooltip: l10n.phoneCountryPickerTooltip,
      position: PopupMenuPosition.under,
      onSelected: (choice) => onPicked(choice.country),
      itemBuilder: (context) => [
        for (final country in countries)
          PopupMenuItem<_CountryChoice>(
            value: _CountryChoice(country),
            child: _CountryRow(
              leading: Text(country.flagEmoji),
              name: phoneCountryName(l10n, country.isoCode),
              dialCode: country.dialCode,
              selected: country == current,
            ),
          ),
        PopupMenuItem<_CountryChoice>(
          value: const _CountryChoice(null),
          child: _CountryRow(
            leading: const Icon(
              Icons.public,
              size: 18,
              color: AppColors.textSecondary,
            ),
            name: l10n.phoneCountryOther,
            selected: current == null,
          ),
        ),
      ],
      child: child,
    );
  }
}

class _CountryRow extends StatelessWidget {
  final Widget leading;
  final String name;
  final String? dialCode;
  final bool selected;

  const _CountryRow({
    required this.leading,
    required this.name,
    this.dialCode,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: AppSpacing.xl,
          child: Center(child: leading),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            name,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: selected ? FontWeight.w600 : null,
            ),
          ),
        ),
        if (dialCode != null) ...[
          const SizedBox(width: AppSpacing.md),
          Text(
            dialCode!,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
