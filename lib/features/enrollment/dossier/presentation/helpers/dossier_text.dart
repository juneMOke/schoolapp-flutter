import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les textes du dossier relevés sur la maquette (TNRA Inscriptions). Sans
/// espacement propre, `Text` hérite de celui de Material (0,25) et la valeur
/// s'élargit : un nom de tuteur se coupait, sa pastille passait à la ligne.
abstract final class PdText {
  /// Valeur d'un repère ou d'une case ; nom et numéro d'un tuteur.
  static const value = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.bleuProfond,
  );

  /// Titre d'une section.
  static const sectionTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.bleuProfond,
  );
}
