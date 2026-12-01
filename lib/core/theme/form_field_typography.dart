import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les styles d'un champ de formulaire selon la fenêtre : un cran plus grands
/// sur poste ([AppBreakpoints.expanded] et plus), où les champs paraissaient
/// petits ; inchangés sur téléphone et tablette.
///
/// La largeur lue est celle de la **fenêtre**, pas celle du champ : dans une
/// grille à trois colonnes sur poste, un champ étroit garde la taille de
/// texte de ses voisins.
abstract final class FormFieldTypography {
  static bool _desktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppBreakpoints.expanded;

  /// Le libellé au-dessus du champ (Lora Bold).
  static TextStyle label(BuildContext context) => _desktop(context)
      ? AppTypography.labelFormDesktop
      : AppTypography.labelFormLarge;

  /// La valeur saisie, et le texte indicatif quand le champ est vide.
  static TextStyle value(BuildContext context) => _desktop(context)
      ? AppTypography.formValueDesktop
      : AppTypography.bodyMedium;
}
