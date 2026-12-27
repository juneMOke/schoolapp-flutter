import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';

/// L'écusson d'une école : deux lettres sur sa couleur. Décoratif — son nom est
/// toujours écrit à côté.
class SchoolBadge extends StatelessWidget {
  final SchoolLook look;
  final double size;

  /// Posé sur la bande de l'école elle-même : un voile clair au lieu de la
  /// couleur, qui s'y confondrait.
  final bool onTint;

  const SchoolBadge({
    super.key,
    required this.look,
    required this.size,
    this.onTint = false,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: onTint ? null : look.tint.gradient,
        color: onTint ? AppColors.textOnDark.withValues(alpha: 0.18) : null,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: AppColors.textOnDark.withValues(alpha: onTint ? 0.3 : 0.18),
          width: size > 40 ? 1.5 : 1,
        ),
      ),
      // La taille de l'écusson ne suit pas le texte : ses lettres non plus.
      child: Text(
        look.initials,
        textScaler: TextScaler.noScaling,
        style: AppTextStyles.body.copyWith(
          fontFamily: AppTypography.serifTitle.fontFamily,
          fontSize: size * 0.4,
          height: 1,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnDark,
        ),
      ),
    ),
  );
}
