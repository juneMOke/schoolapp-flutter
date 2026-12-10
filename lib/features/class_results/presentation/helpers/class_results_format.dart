import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les écritures de Résultats par classe. Le front ne calcule rien : il
/// arrondit pour l'affichage et choisit des teintes.
abstract final class ClassResultsFormat {
  /// « 49,6 » : une décimale, à la façon de la langue. La fiche d'un élève
  /// la montre pour que 49,6 ne se lise pas « 50 » en rouge. Sous le
  /// [seuil], on arrondit vers le bas : 49,96 se lit « 49,9 », jamais
  /// « 50,0 » en rouge.
  static String tenth(
    AppLocalizations l10n,
    double? value, {
    required int seuil,
  }) {
    if (value == null) return '—';
    // La marge absorbe l'erreur des flottants (49,9 × 10 = 498,999…).
    final shown = value < seuil
        ? (value * 10 + 1e-9).floorToDouble() / 10
        : value;
    final text = shown.toStringAsFixed(1);
    return l10n.localeName.startsWith('fr')
        ? text.replaceFirst('.', ',')
        : text;
  }

  /// « 49,6 % » ; « — » sans valeur. Pour la fiche d'un élève.
  static String percentTenth(
    AppLocalizations l10n,
    double? value, {
    required int seuil,
  }) => value == null ? '—' : l10n.rclPercent(tenth(l10n, value, seuil: seuil));

  /// « 74 % » ; « — » sans valeur.
  static String percent(AppLocalizations l10n, double? value) =>
      value == null ? '—' : l10n.rclPercent(ResultsFormat.whole(value));

  static String mention(AppLocalizations l10n, ResultsMention mention) =>
      ResultsMentionLook.label(l10n, mention);

  /// L'encre d'une mention sur cette page : l'ocre de la maquette pour
  /// toutes (classement, cartes, fiche) — la barre et la couleur du % disent
  /// déjà le niveau. Le palmarès garde ses teintes ([ResultsMentionLook]).
  static Color mentionInk(ResultsMention mention) => AppColors.rtbGoldInk;

  /// « Fille » / « Garçon » ; `null` sans genre connu.
  static String? gender(AppLocalizations l10n, ClassroomMemberGender? genre) =>
      switch (genre) {
        ClassroomMemberGender.female => l10n.rclGirl,
        ClassroomMemberGender.male => l10n.rclBoy,
        _ => null,
      };

  /// L'encre d'un pourcentage dans le classement : rouge sous le seuil.
  static Color scoreInk(double? value, int seuil) {
    if (value == null) return AppColors.textMuted;
    return value < seuil ? AppColors.error : AppColors.textPrimary;
  }

  /// (fond, encre) d'une case de la carte Par cours : six tranches (C17).
  static (Color, Color) heat(double? value) {
    if (value == null) return (AppColors.surfaceAlt, AppColors.textMuted);
    if (value >= 80) return (AppColors.rclHeat80, AppColors.rclHeatInkGood);
    if (value >= 70) return (AppColors.rclHeat70, AppColors.rclHeatInkGood);
    if (value >= 60) return (AppColors.rclHeat60, AppColors.rclHeatInkMid);
    if (value >= 50) return (AppColors.rclHeat50, AppColors.rclHeatInkMid);
    if (value >= 40) return (AppColors.rclHeat40, AppColors.rclHeatInkLow);
    return (AppColors.rclHeatLow, AppColors.rclHeatInkLow);
  }

  /// La légende des six tranches, dans l'ordre de la maquette.
  static const heatLegend = <(String, double)>[
    ('< 40', 0),
    ('40-49', 45),
    ('50-59', 55),
    ('60-69', 65),
    ('70-79', 75),
    ('80+', 85),
  ];

  /// L'en-tête d'une colonne du classement : son code (« P3 »), « Examen »
  /// pour l'examen d'un groupe, le libellé d'un groupe à l'année.
  static String columnTitle(AppLocalizations l10n, ClassResultsColumn c) =>
      c.isExam ? l10n.rclColExam : c.code;

  /// La même, en pastille de carte (« Ex. »).
  static String columnShort(AppLocalizations l10n, ClassResultsColumn c) =>
      c.isExam ? l10n.rclColExamShort : c.code;
}
