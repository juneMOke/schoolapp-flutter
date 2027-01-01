import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_actions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_class_change.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_attachments_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_fees_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_guardians_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_identity_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_schooling_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le lot « modification » pose sur les sections : le formulaire
/// d'une section ouverte et le halo d'une section enregistrée.
abstract interface class DossierFormBuilder {
  /// Le formulaire de [section] ; `null` = la section reste en lecture.
  DossierSectionEdit? editOf(DossierSection section, DossierFacts facts);

  /// Change à chaque enregistrement de [section] (M4) ; `null` = rien.
  Object? haloOf(DossierSection section);
}

/// Les six sections (bloc C), dans l'ordre de l'écran. Chaque carte porte la
/// clé de [keys] : « À compléter » y fait défiler (I4, M6).
List<Widget> dossierSectionCards(
  BuildContext context, {
  required DossierFacts facts,
  required DossierActions actions,
  required Map<DossierSection, GlobalKey> keys,
  DossierFormBuilder? formFor,
}) {
  final l10n = AppLocalizations.of(context)!;
  final view = facts.view;
  final onEdit = actions.onEdit;
  VoidCallback? edit(DossierSection s) =>
      onEdit == null ? null : () => onEdit(s);
  bool gapIn(DossierSection s) => view.gaps.any((g) => g.section == s);

  Widget body(DossierSection s) => switch (s) {
    DossierSection.identity => DossierIdentityRead(facts: facts),
    DossierSection.address => DossierAddressRead(facts: facts, onEdit: edit(s)),
    DossierSection.schooling => DossierSchoolingRead(
      facts: facts,
      onEdit: edit(s),
      targetAction: switch (actions.classChange) {
        final change? => DossierClassChangeButton(change: change),
        null => null,
      },
    ),
    DossierSection.guardians => DossierGuardiansRead(
      facts: facts,
      onEdit: edit(s),
    ),
    DossierSection.attachments => DossierAttachmentsRead(
      facts: facts,
      onOpen: actions.onOpenAttachment,
    ),
    DossierSection.fees => DossierFeesRead(
      fees: view.fees,
      onRetry: actions.onRetryFees,
    ),
  };

  String? subtitle(DossierSection s) => switch (s) {
    DossierSection.attachments => l10n.pdSectionAttachmentsHint,
    DossierSection.fees =>
      facts.cycleName == null
          ? l10n.pdSectionFeesHintNoCycle
          : l10n.pdSectionFeesHint(facts.cycleName!.toLowerCase()),
    _ => null,
  };

  DossierSectionAction? action(DossierSection s) {
    final tap = edit(s);
    if (tap == null || !s.editable) return null;
    final adds =
        s == DossierSection.attachments ||
        (s == DossierSection.guardians && view.detail.parents.isEmpty);
    return DossierSectionAction(
      label: adds ? l10n.pdAdd : l10n.pdEdit,
      onTap: tap,
    );
  }

  return [
    for (final s in DossierSection.values)
      DossierSectionCard(
        key: keys[s],
        section: s,
        body: body(s),
        edit: formFor?.editOf(s, facts),
        haloId: formFor?.haloOf(s),
        subtitle: subtitle(s),
        incomplete: gapIn(s),
        action: action(s),
      ),
  ];
}
