import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les écritures des chiffres du tableau de bord.
///
/// Le serveur rend tout à 2 décimales ; l'arrondi à l'unité est un choix
/// d'**affichage** (§1 du contrat) pour les moyennes et les taux. Les
/// pourcentages d'élèves (meilleurs, palmarès) gardent 2 décimales : deux
/// élèves affichés « 62 % » pourraient sinon avoir deux rangs différents.
abstract final class ResultsFormat {
  /// Arrondi à l'unité — vers le bas sous le seuil : 49,6 ne se lit pas
  /// « 50 » en rouge.
  static String rate(double? value, int seuil) =>
      value == null ? '—' : '${value < seuil ? value.floor() : value.round()}';

  /// « 62 » ; « — » sans valeur (non classé, pas de donnée).
  static String whole(double? value) =>
      value == null ? '—' : value.round().toString();

  /// « 91,27 » : deux décimales, virgule décimale (comme le palmarès).
  static String precise(double? value) =>
      value == null ? '—' : value.toStringAsFixed(2).replaceFirst('.', ',');

  /// L'écart arrondi au point ; `0` se lit « stable ».
  static int deltaPoints(double delta) => delta.round();

  /// « +2 pts », « -2 pts », « stable ».
  static String delta(AppLocalizations l10n, double delta) {
    final points = deltaPoints(delta);
    if (points == 0) return l10n.rtbStable;
    return l10n.rtbDeltaPts(points > 0 ? '+$points' : '$points');
  }

  /// La teinte d'une moyenne : rouge sous le seuil, vert à seuil + 20, bleu
  /// entre les deux (maquette `rtbTone`).
  static Color tone(double? value, int seuil) {
    if (value == null) return AppColors.textMuted;
    if (value < seuil) return AppColors.error;
    if (value >= seuil + 20) return AppColors.vertSavane;
    return AppColors.bleuArdoise;
  }

  static String statut(AppLocalizations l10n, ResultsStatut statut) =>
      switch (statut) {
        ResultsStatut.cloturee => l10n.rtbStatutClosed,
        ResultsStatut.enCours => l10n.rtbStatutCurrent,
        ResultsStatut.provisoire => l10n.rtbStatutProvisional,
        ResultsStatut.aVenir => l10n.rtbStatutUpcoming,
        ResultsStatut.unknown => '',
      };

  /// Un groupe clos se dit au masculin (« Clôturé ») : un trimestre.
  static String groupStatut(AppLocalizations l10n, ResultsStatut statut) =>
      statut == ResultsStatut.cloturee
      ? l10n.rtbStatutClosedGroup
      : ResultsFormat.statut(l10n, statut);

  static IconData statutIcon(ResultsStatut statut) => switch (statut) {
    ResultsStatut.cloturee => Icons.lock_outline,
    ResultsStatut.enCours => Icons.edit_outlined,
    ResultsStatut.provisoire => Icons.schedule,
    ResultsStatut.aVenir => Icons.calendar_today_outlined,
    ResultsStatut.unknown => Icons.circle_outlined,
  };

  /// L'allure d'un statut, pour la pastille et les listes du socle.
  static ResultsStatusLook look(
    AppLocalizations l10n,
    ResultsStatut statut, {
    bool group = false,
  }) {
    final (ink, soft) = statutColors(statut);
    return ResultsStatusLook(
      icon: statutIcon(statut),
      label: group
          ? groupStatut(l10n, statut)
          : ResultsFormat.statut(l10n, statut),
      ink: ink,
      soft: soft,
    );
  }

  /// (encre, voile) d'un statut.
  static (Color, Color) statutColors(ResultsStatut statut) => switch (statut) {
    ResultsStatut.cloturee => (AppColors.vertSavane, AppColors.rtbClosedSoft),
    ResultsStatut.enCours || ResultsStatut.provisoire => (
      AppColors.warningInk,
      AppColors.rtbCurrentSoft,
    ),
    ResultsStatut.aVenir ||
    ResultsStatut.unknown => (AppColors.textMuted, AppColors.rtbUpcomingSoft),
  };

  /// « 15 avr. 2027 10:03 » pour une copie hors ligne.
  static String instant(BuildContext context, DateTime at) {
    final material = MaterialLocalizations.of(context);
    final local = at.toLocal();
    final time = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: true,
    );
    return '${material.formatMediumDate(local)} $time';
  }

  /// « 15 avril 2027 » : la date complète de Material, sans son jour de
  /// semaine (« jeudi 15 avril 2027 », « Thursday, April 15, 2027 »).
  static String longDay(BuildContext context, DateTime day) =>
      MaterialLocalizations.of(
        context,
      ).formatFullDate(day).replaceFirst(RegExp(r'^\S+ '), '');

  /// « 15 avr. 2027 » pour l'historique de clôture.
  static String day(BuildContext context, DateTime at) =>
      MaterialLocalizations.of(context).formatMediumDate(at.toLocal());
}
