import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// L'allure d'un statut : son icône, son libellé, son encre et son voile.
/// Chaque écran dit lequel (Clôturée, Ouverte, En cours, À venir…) ; la
/// pastille, la liste à statut et la frise le montrent de la même façon.
@immutable
class ResultsStatusLook {
  final IconData icon;
  final String label;
  final Color ink;
  final Color soft;

  const ResultsStatusLook({
    required this.icon,
    required this.label,
    required this.ink,
    required this.soft,
  });

  @override
  bool operator ==(Object other) =>
      other is ResultsStatusLook &&
      other.icon == icon &&
      other.label == label &&
      other.ink == ink &&
      other.soft == soft;

  @override
  int get hashCode => Object.hash(icon, label, ink, soft);
}

/// Une pastille de statut : icône et libellé, sur le voile du statut.
class ResultsStatusTag extends StatelessWidget {
  final ResultsStatusLook look;

  const ResultsStatusTag({super.key, required this.look});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS - AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: look.soft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(look.icon, size: AppDimensions.rtbStatusIcon, color: look.ink),
          const SizedBox(width: AppDimensions.spacingXS),
          // Sans effet quand l'étiquette tient ; dans une case étroite
          // (téléphone, texte agrandi), le libellé s'abrège au lieu de
          // déborder.
          Flexible(
            child: Text(
              look.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: look.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
