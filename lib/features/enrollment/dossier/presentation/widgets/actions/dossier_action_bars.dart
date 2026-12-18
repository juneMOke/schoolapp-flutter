import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bloc d'actions de la colonne latérale (dès 976) : « Modifier le
/// dossier » (orange), « Fiche d'inscription », « Désactiver l'élève ».
/// Rien à offrir : rien n'est posé.
class DossierActionsPanel extends StatelessWidget {
  final DossierActions actions;

  const DossierActionsPanel({super.key, required this.actions});

  static bool offersAny(DossierActions a) =>
      a.onEditAll != null || a.onPrint != null || a.onDeactivate != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editAll = actions.onEditAll;
    final print = actions.onPrint;
    final deactivate = actions.onDeactivate;
    final buttons = <Widget>[
      if (editAll != null)
        EteeloButton.primary(
          label: l10n.pdEditAll,
          icon: Icons.edit_outlined,
          size: EteeloButtonSize.regular,
          onPressed: actions.editing ? null : editAll,
        ),
      if (print != null)
        DossierOutlineButton(
          icon: Icons.print_outlined,
          label: l10n.pdSheet,
          semanticLabel: l10n.pdSheet,
          onTap: print,
        ),
      if (deactivate != null)
        DossierOutlineButton(
          icon: Icons.person_remove_outlined,
          label: l10n.pdDeactivate,
          semanticLabel: l10n.pdDeactivate,
          onTap: deactivate,
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            buttons[i],
          ],
        ],
      ),
    );
  }
}

/// Bloc E · la barre basse (sous 976) : Désactiver · Fiche · Modifier.
/// Sous 760, libellés courts et « Désactiver » en icône seule.
class DossierBottomBar extends StatelessWidget {
  final DossierActions actions;
  final bool phone;

  const DossierBottomBar({
    super.key,
    required this.actions,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editAll = actions.onEditAll;
    final print = actions.onPrint;
    final deactivate = actions.onDeactivate;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(PdDim.bottomBarPadding),
          child: Row(
            children: [
              if (deactivate != null) ...[
                DossierOutlineButton(
                  icon: Icons.person_remove_outlined,
                  label: phone ? null : l10n.pdDeactivateShort,
                  semanticLabel: l10n.pdDeactivate,
                  onTap: deactivate,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (print != null) ...[
                Expanded(
                  flex: 2,
                  child: DossierOutlineButton(
                    icon: Icons.print_outlined,
                    label: phone ? l10n.pdSheetShort : l10n.pdSheet,
                    semanticLabel: l10n.pdSheet,
                    onTap: print,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (editAll != null)
                Expanded(
                  flex: 3,
                  child: EteeloButton.primary(
                    label: phone ? l10n.pdEdit : l10n.pdEditAll,
                    tooltip: l10n.pdEditAll,
                    icon: Icons.edit_outlined,
                    size: EteeloButtonSize.regular,
                    onPressed: actions.editing ? null : editAll,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
