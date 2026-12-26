import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés et teintes du module RH · Personnel, en un seul endroit : la
/// liste, les barres et le PDF disent la même chose avec les mêmes mots.
abstract final class HrPersonnelLabels {
  static String category(AppLocalizations l10n, HrCategoryKey key) {
    final category = key.category;
    return category == null
        ? l10n.hrCategoryUnknown
        : StaffLabels.category(l10n, category);
  }

  /// Teinte de la barre d'une catégorie.
  static IconData categoryIcon(HrCategoryKey key) => switch (key) {
    HrCategoryKey.teacher => Icons.menu_book_outlined,
    HrCategoryKey.administrative => Icons.work_outline_rounded,
    HrCategoryKey.support => Icons.gpp_good_outlined,
    HrCategoryKey.unknown => Icons.help_outline_rounded,
  };

  static Color categoryColor(HrCategoryKey key) => switch (key) {
    HrCategoryKey.teacher => AppColors.hrCategoryTeacher,
    HrCategoryKey.administrative => AppColors.hrCategoryAdministrative,
    HrCategoryKey.support => AppColors.hrCategorySupport,
    HrCategoryKey.unknown => AppColors.hrCategoryUnknown,
  };

  /// Encre du libellé d'une catégorie, lisible sur blanc.
  static Color categoryInk(HrCategoryKey key) => switch (key) {
    HrCategoryKey.teacher => AppColors.hrCategoryTeacherInk,
    HrCategoryKey.administrative => AppColors.hrCategoryAdministrativeInk,
    HrCategoryKey.support => AppColors.hrCategorySupportInk,
    HrCategoryKey.unknown => AppColors.hrCategoryUnknownInk,
  };

  static String band(AppLocalizations l10n, HrSeniorityBand band) =>
      switch (band) {
        HrSeniorityBand.underTwo => l10n.hrBandUnderTwo,
        HrSeniorityBand.twoToFive => l10n.hrBandTwoToFive,
        HrSeniorityBand.sixToTen => l10n.hrBandSixToTen,
        HrSeniorityBand.overTen => l10n.hrBandOverTen,
      };

  /// La même, quand la place manque : « < 2 ans ».
  static String bandShort(AppLocalizations l10n, HrSeniorityBand band) =>
      switch (band) {
        HrSeniorityBand.underTwo => l10n.hrBandUnderTwoShort,
        HrSeniorityBand.overTen => l10n.hrBandOverTenShort,
        _ => HrPersonnelLabels.band(l10n, band),
      };

  /// La part de [count] dans [total], en pour cent entier ; 0 sans total.
  static int percent(int count, int total) =>
      total == 0 ? 0 : (count * 100 / total).round();

  /// « 3 ans », « moins d'1 an », ou « entrée non renseignée ».
  static String seniority(
    AppLocalizations l10n, {
    required String? entryDate,
    required String today,
  }) {
    final years = HrSeniority.yearsAt(entryDate, today);
    return years == null
        ? l10n.hrSeniorityUnknown
        : l10n.hrSeniorityYears(years);
  }

  /// L'ancienneté que le serveur a comptée ; « non renseignée » sans date
  /// d'entrée.
  static String seniorityOf(AppLocalizations l10n, int? years) =>
      years == null ? l10n.hrSeniorityUnknown : l10n.hrSeniorityYears(years);

  /// « 09/2018 » depuis `2018-09-01` ; `null` si la date ne se lit pas.
  static String? monthYear(String? day) {
    final date = HrSeniority.entryOf(day);
    if (date == null) return null;
    return '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// « 15/09/2023 » depuis `2023-09-15` ; `null` si la date ne se lit pas.
  static String? dayMonthYear(String? day) {
    final date = HrSeniority.entryOf(day);
    if (date == null) return null;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  /// La moyenne au dixième, avec le séparateur de la langue (« 7,6 »).
  static String decimal(AppLocalizations l10n, double value) {
    final tenths = (value * 10).round();
    return l10n.hrDecimal(tenths ~/ 10, tenths % 10);
  }

  /// Ce que la liste montre : la catégorie et/ou « recherche », sinon « tout le
  /// personnel ». Le sous-titre de la liste, le vide filtré et le PDF la
  /// partagent.
  ///
  /// [quoted] : le texte cherché entre guillemets. Faux dans une phrase qui
  /// met déjà toute la portée entre guillemets.
  static String scope(
    AppLocalizations l10n,
    HrRosterQuery query, {
    bool quoted = true,
  }) {
    final text = query.text.trim();
    final category = query.category;
    final parts = [
      if (category != null) HrPersonnelLabels.category(l10n, category),
      if (query.seniority case final value?) band(l10n, value),
      if (query.incompleteOnly) l10n.hrDashIncompleteChip,
      if (query.hasText) quoted ? l10n.hrRosterScopeSearch(text) : text,
    ];
    return parts.isEmpty ? l10n.hrRosterScopeAll : parts.join(' · ');
  }
}
