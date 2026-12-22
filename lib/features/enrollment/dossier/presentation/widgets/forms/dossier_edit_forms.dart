import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sections.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_address_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_attachments_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_form_footer.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_guardians_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_identity_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_schooling_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les formulaires des sections ouvertes, lus de l'état de la
/// modification : chaque section ouverte reçoit ses champs et son pied.
class DossierEditForms implements DossierFormBuilder {
  final DossierEditState state;

  /// La barre basse porte « Annuler » · « Enregistrer » (une section, sous
  /// 976) : le pied ne les répète pas.
  final bool barCarriesButtons;
  final ValueChanged<DossierSection> onCancel;
  final ValueChanged<DossierSection> onSave;

  const DossierEditForms({
    required this.state,
    required this.barCarriesButtons,
    required this.onCancel,
    required this.onSave,
  });

  @override
  DossierSectionEdit? editOf(DossierSection section, DossierFacts facts) {
    if (!state.isOpen(section)) return null;
    final Widget form = switch (section) {
      DossierSection.identity => const _WithLegend(
        child: DossierIdentityForm(),
      ),
      DossierSection.address => const DossierAddressForm(),
      DossierSection.schooling => DossierSchoolingForm(facts: facts),
      DossierSection.guardians => DossierGuardiansForm(
        detail: facts.view.detail,
      ),
      DossierSection.attachments => DossierAttachmentsForm(facts: facts),
      DossierSection.fees => const SizedBox.shrink(),
    };
    return DossierSectionEdit(
      form: form,
      footer: DossierFormFooter(
        section: section,
        buttons: !barCarriesButtons,
        onCancel: () => onCancel(section),
        onSave: () => onSave(section),
      ),
    );
  }

  @override
  Object? haloOf(DossierSection section) =>
      state.saved.contains(section) ? state.savedTick : null;
}

/// Sous les champs de l'identité (spec v2.2, R16) : « ⓘ Les champs
/// facultatifs peuvent attendre… » — les pastilles disent le reste.
class _WithLegend extends StatelessWidget {
  final Widget child;

  const _WithLegend({required this.child});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: PdDim.editGlyph,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.pdIdentityOptionalNote, style: style)),
          ],
        ),
      ],
    );
  }
}
