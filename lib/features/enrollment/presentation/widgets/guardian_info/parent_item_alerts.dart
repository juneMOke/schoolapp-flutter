import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_duplicate_alert.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_probe.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la carte d'un tuteur doit signaler sur ses numéros et son
/// identité, et ce qui en bloque l'enregistrement :
/// - un numéro incomplet (longueur du pays, ou 8 à 15 chiffres) ;
/// - R13 : un numéro qui appartient déjà à un autre parent — bloquant ;
/// - R13 entre deux tuteurs du même élève — bloquant ;
/// - R15 : un homonyme exact — simple alerte, qu'on écarte.
class ParentItemAlerts {
  final ParentItemValue value;
  final ParentItemValue initial;
  final ParentItemProbeResult probe;
  final List<String> otherGuardianPhones;
  final bool homonymDismissed;

  const ParentItemAlerts({
    required this.value,
    required this.initial,
    required this.probe,
    required this.otherGuardianPhones,
    required this.homonymDismissed,
  });

  List<String> get _phones => [value.phoneNumber, ...value.secondaryPhones];

  bool _sharedInDossier(String phone) =>
      phone.trim().isNotEmpty &&
      otherGuardianPhones.any((o) => PhoneNumberFormat.sameNumber(o, phone));

  /// Indices des numéros en conflit (propriétaire ailleurs, ou partagé dans
  /// le dossier).
  bool get blocking {
    for (var i = 0; i < _phones.length; i++) {
      if (probe.owners.containsKey(i) || _sharedInDossier(_phones[i])) {
        return true;
      }
    }
    return false;
  }

  /// Erreur sous chaque champ, principal en tête.
  List<String?> phoneErrors(AppLocalizations l10n) => [
    for (var i = 0; i < _phones.length; i++) _errorFor(l10n, i),
  ];

  String? _errorFor(AppLocalizations l10n, int index) {
    final phone = _phones[index].trim();
    if (phone.isEmpty) return null;
    final inherited = index == 0
        ? initial.phoneNumber
        : _inheritedSecondary(phone);
    if (!ParentItemValue.isPhoneAcceptable(phone, initialPhone: inherited)) {
      final country = PhoneCountry.ofE164(
        PhoneNumberFormat.canonicalE164(phone),
      );
      return country == null
          ? l10n.phoneNumberForeignInvalid
          : l10n.phoneNumberIncomplete(country.nationalLength);
    }
    final owner = probe.owners[index];
    if (owner != null) return l10n.guardianPhoneOwnedInline(_nameOf(owner));
    if (_sharedInDossier(phone)) return l10n.guardianPhoneSharedInDossier;
    return null;
  }

  String? _inheritedSecondary(String phone) =>
      initial.secondaryPhones.contains(phone) ? phone : null;

  static String _nameOf(LocalParent parent) => PersonNameFormat.full(
    lastName: parent.lastName,
    surname: parent.surname,
    firstName: parent.firstName,
  );

  /// L'alerte en tête de carte : la rouge (R13) prime sur l'ambre (R15).
  Widget? buildBanner(
    BuildContext context, {
    required bool editable,
    required ValueChanged<String> onRemoveNumber,
    required ValueChanged<LocalParent>? onLinkParent,
    required VoidCallback onDismissHomonym,
  }) {
    final l10n = AppLocalizations.of(context)!;
    for (var i = 0; i < _phones.length; i++) {
      final owner = probe.owners[i];
      if (owner == null) continue;
      final phone = _phones[i].trim();
      return GuardianDuplicateAlert(
        blocking: true,
        title: l10n.guardianPhoneOwnedTitle,
        body: l10n.guardianPhoneOwnedBody(phone, _nameOf(owner)),
        primaryLabel: l10n.guardianPhoneRemoveThis,
        onPrimary: editable ? () => onRemoveNumber(phone) : null,
        secondaryLabel: l10n.guardianLinkSameParent,
        onSecondary: editable && onLinkParent != null
            ? () => onLinkParent(owner)
            : null,
      );
    }
    final homonym = probe.homonym;
    if (homonym == null || homonymDismissed) return null;
    final phones = [
      if ((homonym.phoneNumber ?? '').isNotEmpty) homonym.phoneNumber!,
      ...homonym.secondaryPhones,
    ];
    return GuardianDuplicateAlert(
      blocking: false,
      title: l10n.guardianHomonymTitle,
      body: l10n.guardianHomonymBody(_nameOf(homonym), phones.join(' · ')),
      primaryLabel: l10n.guardianHomonymLink,
      onPrimary: editable && onLinkParent != null
          ? () => onLinkParent(homonym)
          : null,
      secondaryLabel: l10n.guardianHomonymDismiss,
      onSecondary: onDismissHomonym,
    );
  }
}
