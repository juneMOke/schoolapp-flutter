import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_save_buttons.dart';

/// La barre sombre de la modification, qui monte du bas (M2) :
/// « Modifier le dossier » à toutes les largeurs (R6 : « Modification du
/// dossier : {n} sections ouvertes » · « Annuler » · « Enregistrer les
/// modifications »), et une section seule sous 976 (« Annuler » ·
/// « Enregistrer »). Sur téléphone, le crayon seul tient lieu de texte.
class DossierEditBar extends StatelessWidget {
  final String? label;
  final String? saveLabel;
  final bool compact;
  final bool saving;
  final bool retry;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const DossierEditBar({
    super.key,
    required this.onCancel,
    required this.onSave,
    this.label,
    this.saveLabel,
    this.compact = false,
    this.saving = false,
    this.retry = false,
  });

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final reduce = etReduceMotion(context);
    final buttons = DossierSaveButtons(
      tone: AppColors.terreCuite,
      saving: saving,
      retry: retry,
      onDark: true,
      saveLabel: saveLabel,
      onCancel: onCancel,
      onSave: onSave,
    );
    return EtRiseIn(
      duration: reduce ? Duration.zero : AppMotion.layout,
      curve: AppMotion.outCurve,
      offset: const Offset(0, PdDim.barRise),
      child: ColoredBox(
        color: AppColors.surfaceDark,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(PdDim.bottomBarPadding),
            child: Row(
              children: [
                const Icon(
                  Icons.edit_outlined,
                  size: PdDim.editBarIcon,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppSpacing.sm),
                if (compact || label == null)
                  // Téléphone (img28) : les boutons à droite, réduits plutôt
                  // que de déborder sous un texte agrandi.
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: buttons,
                    ),
                  )
                else ...[
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  buttons,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
