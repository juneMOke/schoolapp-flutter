import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Annuler » · « Enregistrer » d'une section, à la teinte du bloc.
/// Pendant l'écriture : « Enregistrement… » et l'icône qui tourne (M4) ;
/// après un échec local : « Réessayer » (Q6).
class DossierSaveButtons extends StatelessWidget {
  final Color tone;
  final bool saving;
  final bool retry;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  /// Sur la barre sombre : contour clair, « Enregistrer » terre cuite.
  final bool onDark;

  const DossierSaveButtons({
    super.key,
    required this.tone,
    required this.saving,
    required this.retry,
    required this.onCancel,
    required this.onSave,
    this.onDark = false,
    this.saveLabel,
    this.expand = false,
  });

  /// Sur la barre basse d'un téléphone : les deux boutons se partagent la
  /// largeur (img28) et le libellé passe en ellipse plutôt que de déborder.
  final bool expand;

  /// « Enregistrer les modifications » (barre de « Modifier le dossier »).
  final String? saveLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const size = Size(0, AppDimensions.minTouchTarget);
    final label = saving
        ? l10n.pdSaving
        : (retry ? l10n.pdRetry : (saveLabel ?? l10n.pdSave));
    final glyph = Icon(
      saving ? Icons.sync_rounded : Icons.check_rounded,
      size: PdDim.editBarIcon,
    );
    final cancel = OutlinedButton(
      onPressed: saving ? null : onCancel,
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        foregroundColor: onDark ? AppColors.textOnDark : AppColors.bleuProfond,
        backgroundColor: onDark ? null : AppColors.surfaceRaised,
        side: BorderSide(
          color: onDark ? AppColors.textOnDark : AppColors.borderStrong,
        ),
        textStyle: AppTypography.labelLarge,
        shape: const StadiumBorder(),
      ),
      child: Text(l10n.cancel),
    );
    final save = FilledButton.icon(
      onPressed: saving ? null : onSave,
      icon: saving ? AssistantSpin(child: glyph) : glyph,
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        minimumSize: size,
        backgroundColor: onDark ? AppColors.terreCuite : tone,
        disabledBackgroundColor: onDark ? AppColors.terreCuite : tone,
        foregroundColor: AppColors.textOnDark,
        disabledForegroundColor: AppColors.textOnDark,
        textStyle: AppTypography.labelLarge,
        shape: const StadiumBorder(),
      ),
    );
    return Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (expand) Expanded(child: cancel) else cancel,
        const SizedBox(width: AppSpacing.sm),
        if (expand) Expanded(flex: 2, child: save) else save,
      ],
    );
  }
}
