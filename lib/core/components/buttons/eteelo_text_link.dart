import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un lien d'action en texte : « Voir les 57 inscriptions de la période → »,
/// « Tout effacer ». Une cible de 48 dp, l'encre de l'appelant, souligné à
/// la demande ; le texte garde la police de l'écran (un `TextButton`
/// reprend celle du thème des boutons).
class EteeloTextLink extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;
  final bool underline;
  final Color color;
  final TextStyle? style;

  const EteeloTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.underline = false,
    this.color = AppColors.bleuProfond,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final text = (style ?? AppTextStyles.bodyStrong).copyWith(
      color: color,
      decoration: underline ? TextDecoration.underline : null,
      decorationColor: color,
    );
    final icon = trailingIcon;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(label, style: text)),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.tight),
                Icon(icon, size: text.fontSize, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
