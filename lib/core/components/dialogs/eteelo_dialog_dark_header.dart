import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// En-tête sombre partagé par les modales de l'application : même bandeau
/// Bleu Profond texturé Kuba que les AppBar de pages, pour qu'une popin
/// n'arrive pas comme un objet étranger au reste de l'écran.

/// En-tête sombre : sur-titre or-doux (MAJUSCULES) + titre blanc + pastille
/// optionnelle (statut/solde) + croix de fermeture. Fond Bleu Profond texturé
/// Kuba, comme l'AppBar des pages de l'application.
class EteeloDialogDarkHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;

  /// Pastille devant le titre (opt-in) ; absente par défaut.
  final Widget? leading;

  /// Le sur-titre tel quel, sans capitales (opt-in) ; capitales par défaut.
  final bool uppercaseEyebrow;
  final VoidCallback onClose;

  /// Le style du titre ; `null` : le titre Lora du socle.
  final TextStyle? titleStyle;

  /// Lignes permises au titre (1 par défaut, tronqué au-delà).
  final int titleMaxLines;

  /// Sous le titre, dans le bandeau sombre (chiffres d'une classe…).
  /// Absent par défaut.
  final Widget? bottom;

  /// Les deux couleurs du bandeau ; `null` : le bleu du socle. Un changement
  /// passe en fondu.
  final List<Color>? colors;

  const EteeloDialogDarkHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.onClose,
    this.trailing,
    this.leading,
    this.uppercaseEyebrow = true,
    this.titleStyle,
    this.titleMaxLines = 1,
    this.bottom,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.modeSwitch,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors:
              colors ?? const [AppColors.bleuProfond, AppColors.bleuArdoise],
        ),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingM,
              AppDimensions.spacingM,
              AppDimensions.spacingS,
              AppDimensions.spacingM,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: AppDimensions.spacingM),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            uppercaseEyebrow ? eyebrow.toUpperCase() : eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.orDoux,
                              letterSpacing: AppTypography.eyebrowLetterSpacing,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingXS),
                          Text(
                            title,
                            maxLines: titleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style:
                                titleStyle ??
                                AppTextStyles.totalAmountLora.copyWith(
                                  fontSize: 24,
                                  color: AppColors.textOnDark,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: AppDimensions.spacingS),
                      trailing!,
                    ],
                    const SizedBox(width: AppDimensions.spacingXS),
                    IconButton(
                      onPressed: onClose,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: AppColors.textOnDark,
                    ),
                  ],
                ),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.spacingM,
                      right: AppDimensions.spacingS,
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Liseré or-doux (dégradé horizontal, opacité .55) séparant l'en-tête.
class EteeloDialogGoldDivider extends StatelessWidget {
  const EteeloDialogGoldDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.orDoux.withValues(alpha: 0),
            AppColors.orDoux.withValues(alpha: 0.55),
            AppColors.orDoux.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
