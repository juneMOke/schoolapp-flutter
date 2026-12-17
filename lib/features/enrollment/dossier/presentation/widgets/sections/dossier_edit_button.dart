import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';

/// « Modifier » / « Ajouter » : pilule contour à la teinte de la section,
/// cible de 48 dp.
class DossierEditButton extends StatelessWidget {
  final String label;
  final Color tone;
  final VoidCallback onTap;
  final String? semanticLabel;

  const DossierEditButton({
    super.key,
    required this.label,
    required this.tone,
    required this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel ?? label,
    excludeSemantics: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Center(
        widthFactor: 1,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.edit_outlined, size: PdDim.editGlyph),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: tone,
            minimumSize: const Size(0, PdDim.editHeight),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            textStyle: AppTypography.labelLarge,
            side: BorderSide(color: PdTones.line(tone)),
            shape: const StadiumBorder(),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
      ),
    ),
  );
}
