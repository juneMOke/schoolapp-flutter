import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le pied d'une modale carte : ses actions côte à côte, de même largeur,
/// l'action principale à droite. Quand chacune n'aurait plus
/// [AppDimensions.dialogActionMinWidth], elles s'empilent, l'action
/// principale en tête — les libellés longs ne se serrent jamais.
///
/// [actions] va de la plus discrète à la principale.
class EteeloDialogActions extends StatelessWidget {
  final List<Widget> actions;

  /// Côte à côte, chaque bouton garde sa largeur : le premier à gauche, les
  /// autres à droite (fenêtres de l'assistant v2.2). Désactivé par défaut :
  /// les boutons se partagent alors la ligne à parts égales.
  final bool spread;

  const EteeloDialogActions({
    super.key,
    required this.actions,
    this.spread = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth <
            actions.length * AppDimensions.dialogActionMinWidth;
        if (stacked) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, action) in actions.reversed.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                action,
              ],
            ],
          );
        }
        if (spread) {
          // Trop longs pour tenir côte à côte (traduction, texte ×1,3) : les
          // boutons s'empilent, le dernier (le geste principal) en haut.
          return OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            overflowSpacing: AppSpacing.sm,
            overflowAlignment: OverflowBarAlignment.end,
            overflowDirection: VerticalDirection.up,
            children: actions,
          );
        }
        return Row(
          children: [
            for (final (i, action) in actions.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: action),
            ],
          ],
        );
      },
    ),
  );
}
