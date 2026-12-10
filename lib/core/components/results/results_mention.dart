import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mentions (seuils 50 / 60 / 70 / 80 / 90), partagées par Résultats par
/// classe et le Palmarès : une seule source pour libellés et couleurs.
enum ResultsMention {
  passable('PASSABLE'),
  satisfaction('SATISFACTION'),
  distinction('DISTINCTION'),
  grandeDistinction('GRANDE_DISTINCTION'),
  plusGrandeDistinction('PLUS_GRANDE_DISTINCTION');

  const ResultsMention(this.wire);
  final String wire;

  /// `null` sous 50 %, pour un non classé, ou pour un code inconnu.
  static ResultsMention? fromWire(Object? value) {
    for (final mention in values) {
      if (mention.wire == value) return mention;
    }
    return null;
  }
}

/// Le « look » d'une mention : libellé, encre, fond. `null` = sous le seuil.
/// Or pour les deux plus hautes, vert pour Distinction et Satisfaction,
/// bleu pour Passable, rouge sous le seuil (maquette Résultats par classe).
abstract final class ResultsMentionLook {
  static String label(AppLocalizations l10n, ResultsMention? mention) =>
      switch (mention) {
        ResultsMention.passable => l10n.rclMentionPassable,
        ResultsMention.satisfaction => l10n.rclMentionSatisfaction,
        ResultsMention.distinction => l10n.rclMentionDistinction,
        ResultsMention.grandeDistinction => l10n.rclMentionGrande,
        ResultsMention.plusGrandeDistinction => l10n.rclMentionPlusGrande,
        null => l10n.rclBelowThreshold,
      };

  static Color ink(ResultsMention? mention) => switch (mention) {
    ResultsMention.grandeDistinction ||
    ResultsMention.plusGrandeDistinction => AppColors.rtbGoldInk,
    ResultsMention.distinction ||
    ResultsMention.satisfaction => AppColors.rtbUpInk,
    ResultsMention.passable => AppColors.bleuArdoise,
    null => AppColors.rtbDownInk,
  };

  static Color soft(ResultsMention? mention) => switch (mention) {
    ResultsMention.grandeDistinction ||
    ResultsMention.plusGrandeDistinction => AppColors.rtbCurrentSoft,
    ResultsMention.distinction ||
    ResultsMention.satisfaction => AppColors.rtbClosedSoft,
    ResultsMention.passable => AppColors.surfaceAlt,
    null => AppColors.rtbDownSoft,
  };

  /// L'étiquette d'une mention (fiche, palmarès).
  static ResultsStatusLook tag(
    AppLocalizations l10n,
    ResultsMention? mention,
  ) => ResultsStatusLook(
    icon: mention == null
        ? Icons.trending_down
        : Icons.workspace_premium_outlined,
    label: label(l10n, mention),
    ink: ink(mention),
    soft: soft(mention),
  );
}
