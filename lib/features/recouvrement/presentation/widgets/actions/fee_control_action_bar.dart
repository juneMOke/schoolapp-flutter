import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_selection_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// **La barre n'existe que quand une sélection existe.**
///
/// Elle porte les sorties de l'écran — un document, un marquage — et une
/// échappatoire. Tant que rien n'est coché, elle n'occupe aucune place : une
/// barre d'actions vide apprend à ne plus la regarder.
///
/// Ordre de la spec (§4.6 D) : liste d'appel, relance des parents, marquage,
/// désélection.
class FeeControlActionBar extends StatelessWidget {
  /// Édite la liste d'appel des élèves cochés.
  final VoidCallback? onCallList;

  /// Ouvre la relance des parents des cochés (O4) ; `null` hors ligne — la
  /// relance attend le réseau (Q2), le bouton reste visible mais inactif.
  final VoidCallback? onNotify;

  /// Ajoute les cochés à la liste de travail des renvois.
  final VoidCallback onMark;

  const FeeControlActionBar({
    super.key,
    required this.onCallList,
    this.onNotify,
    required this.onMark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<FeeControlSelectionCubit, FeeControlSelectionState>(
      buildWhen: (prev, curr) => prev.selected.length != curr.selected.length,
      builder: (context, selection) {
        final count = selection.selected.length;

        return AnimatedSwitcher(
          duration: AppMotion.layout,
          switchInCurve: AppMotion.outCurve,
          switchOutCurve: AppMotion.inCurve,
          child: count == 0
              ? const SizedBox.shrink(key: ValueKey('fee-control-actions-off'))
              : Padding(
                  key: const ValueKey('fee-control-actions'),
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.spacingM,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingM,
                      vertical: AppDimensions.spacingS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.billingHelpSurface,
                      border: Border.all(color: AppColors.billingHelpBorder),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.spacingM,
                      ),
                    ),
                    child: Wrap(
                      spacing: AppDimensions.spacingS,
                      runSpacing: AppDimensions.spacingS,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Annoncé : le nombre de cochés change sans que rien ne
                        // bouge à l'écran pour qui ne voit pas les cases.
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.feeControlSelectionCount(count),
                            style: AppTextStyles.bodyStrong.copyWith(
                              color: AppColors.bleuArdoise,
                            ),
                          ),
                        ),
                        EteeloButton.ghost(
                          label: l10n.feeControlCallListAction,
                          icon: Icons.print_outlined,
                          onPressed: onCallList,
                          fullWidth: false,
                          size: EteeloButtonSize.compact,
                        ),
                        EteeloButton.ghost(
                          label: l10n.feeControlNotifyAction,
                          icon: Icons.chat_bubble_outline,
                          onPressed: onNotify,
                          tooltip: onNotify == null
                              ? l10n.feeControlNotifyOfflineTooltip
                              : null,
                          fullWidth: false,
                          size: EteeloButtonSize.compact,
                        ),
                        PermissionGate.access(
                          kRecoveryFollowUpWriteAccess,
                          child: EteeloButton.primary(
                            label: l10n.feeControlMarkAction,
                            icon: Icons.person_off_outlined,
                            onPressed: onMark,
                            fullWidth: false,
                            size: EteeloButtonSize.compact,
                          ),
                        ),
                        // Sortie sans conséquence, toujours en dernier.
                        EteeloButton.ghost(
                          label: l10n.feeControlDeselectAction,
                          onPressed: () => context
                              .read<FeeControlSelectionCubit>()
                              .clearSelection(),
                          fullWidth: false,
                          size: EteeloButtonSize.compact,
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
