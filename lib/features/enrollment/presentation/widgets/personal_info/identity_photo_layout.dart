import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// L'étape « Identité » avec sa photo : l'emplacement en colonne fixe à
/// gauche de la grille, comme sur une carte d'élève ; au-dessus et centré
/// quand la grille n'aurait plus [reflowBelow].
class IdentityPhotoLayout extends StatelessWidget {
  final Widget? photo;
  final Widget fields;

  /// Largeur de grille sous laquelle la photo passe au-dessus ; l'assistant
  /// v2, dont la carte est plus étroite, garde la photo à gauche plus bas.
  final double reflowBelow;

  const IdentityPhotoLayout({
    super.key,
    required this.photo,
    required this.fields,
    this.reflowBelow = AppDimensions.photoSlotReflowBelow,
  });

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo == null) return fields;
    return LayoutBuilder(
      builder: (context, constraints) {
        final room =
            constraints.maxWidth -
            AppDimensions.photoSlotColumn -
            AppSpacing.xl;
        if (room < reflowBelow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: photo),
              const SizedBox(height: AppSpacing.xl),
              fields,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tab parcourt la photo d'un bloc, pas ses boutons entre deux
            // champs voisins.
            FocusTraversalGroup(child: photo),
            const SizedBox(width: AppSpacing.xl),
            Expanded(child: fields),
          ],
        );
      },
    );
  }
}
