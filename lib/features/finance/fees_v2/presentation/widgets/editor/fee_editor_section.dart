import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un bloc blanc de la fenêtre d'un frais (identité, échéances, niveaux,
/// portée), posé sur le fond clair du corps.
class FeeEditorSection extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const FeeEditorSection({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
      ),
      // Au premier plan : un en-tête teinté ne mange pas l'arrondi.
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.finBillCardBorder),
      ),
      child: child,
    );
  }
}
