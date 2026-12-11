import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et les chiffres de l'écran des bulletins.
abstract final class BulletinsFormat {
  static const dash = '—';

  /// Le nom long d'une case : « 4ème période », « 2ème trimestre »,
  /// « Étape 2 » (ou le nom donné par la grille du CPL).
  static String unite(AppLocalizations l10n, BulletinUnite unite) =>
      switch (unite.kind) {
        BulletinUniteKind.etape =>
          unite.libelle ?? l10n.bulletinsStageLabel(unite.rangAnnee),
        BulletinUniteKind.periode => l10n.bulletinsPeriodOrdinal(
          unite.rangAnnee,
        ),
        BulletinUniteKind.semestre =>
          unite.rythme == 'SEMESTER'
              ? l10n.bulletinsSemesterOrdinal(unite.rangAnnee)
              : l10n.bulletinsTrimesterOrdinal(unite.rangAnnee),
      };

  /// Le nom court de la case de la ligne d'étapes : « P4 », « 2ème trim. ».
  static String code(AppLocalizations l10n, BulletinUnite unite) =>
      switch (unite.kind) {
        BulletinUniteKind.etape =>
          unite.code ?? l10n.bulletinsStageShort(unite.rangAnnee),
        BulletinUniteKind.periode =>
          unite.code ?? l10n.bulletinsPeriodShort(unite.rangAnnee),
        BulletinUniteKind.semestre =>
          unite.rythme == 'SEMESTER'
              ? l10n.bulletinsSemesterShort(unite.rangAnnee)
              : l10n.bulletinsTrimesterShort(unite.rangAnnee),
      };

  /// « 2ème trimestre (avec l'examen) » : le nom dans une phrase.
  static String uniteAvecExamen(AppLocalizations l10n, BulletinUnite unite) =>
      unite.examen
      ? l10n.bulletinsWithExamName(BulletinsFormat.unite(l10n, unite))
      : BulletinsFormat.unite(l10n, unite);

  /// Jusqu'où le bulletin annuel est rempli : « rempli jusqu'à la 4ème
  /// période », « rempli jusqu'à l'examen du 2ème trimestre ».
  static String rempli(AppLocalizations l10n, BulletinUnite unite) {
    // L'article suit le genre : « la 4ème période », « au 2ème trimestre ».
    final kind = switch (unite.kind) {
      BulletinUniteKind.periode => 'periode',
      BulletinUniteKind.semestre => 'masculin',
      BulletinUniteKind.etape => 'other',
    };
    final name = BulletinsFormat.unite(l10n, unite);
    return unite.examen
        ? l10n.bulletinsFilledToExam(kind, name)
        : l10n.bulletinsFilledTo(kind, name);
  }

  /// « 09/04/2027 ».
  static String day(DateTime? value) {
    if (value == null) return dash;
    final d = value.day.toString().padLeft(2, '0');
    final m = value.month.toString().padLeft(2, '0');
    return '$d/$m/${value.year}';
  }

  /// « 09/04 » : la date d'une case.
  static String dayShort(DateTime value) {
    final d = value.day.toString().padLeft(2, '0');
    final m = value.month.toString().padLeft(2, '0');
    return '$d/$m';
  }

  /// « 77 % » ; sans valeur : « — ». Le même arrondi que Résultats par
  /// classe (jamais au-dessus d'un seuil franchi).
  static String percent(AppLocalizations l10n, double? value) =>
      value == null ? dash : l10n.rclPercent(ResultsFormat.whole(value));

  /// « 8 déc. 2026, 10:12 » : la date d'une copie gardée.
  static String dateTime(BuildContext context, DateTime? value) {
    if (value == null) return dash;
    final dates = MaterialLocalizations.of(context);
    final time = dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(value),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '${dates.formatMediumDate(value)}, $time';
  }

  /// Le même jour civil, à l'heure de l'appareil.
  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
