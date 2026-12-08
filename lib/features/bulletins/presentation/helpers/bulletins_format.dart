import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et les chiffres de l'écran des bulletins.
abstract final class BulletinsFormat {
  /// Le nom donné par le serveur, sinon « Étape n » ou « Période n ».
  static String unite(AppLocalizations l10n, BulletinUnite unite) =>
      unite.libelle ??
      (unite.etape
          ? l10n.bulletinsStageLabel(unite.numero)
          : l10n.bulletinsPeriodLabel(unite.numero));

  /// Le nom de famille, en majuscules (norme de l'application).
  static String nom(BulletinScelle b) =>
      b.nom.isEmpty ? PalmaresFormat.dash : b.nom.toUpperCase();

  /// Post-nom et prénom ; `null` pour un dossier incomplet.
  static String? autresNoms(BulletinScelle b) {
    final parts = [
      b.postNom,
      b.prenom,
    ].whereType<String>().where((p) => p.trim().isNotEmpty);
    return parts.isEmpty ? null : parts.join(' ').toUpperCase();
  }

  static String fullName(BulletinScelle b) =>
      [nom(b), ?autresNoms(b)].join(' ');

  static String place(AppLocalizations l10n, BulletinScelle b) => b.rang == null
      ? l10n.bulletinsNotRankedShort
      : l10n.bulletinsRank(b.rang!);

  static String percent(AppLocalizations l10n, BulletinScelle b) {
    final value = b.pourcentage;
    if (b.rang == null || value == null) return l10n.bulletinsNotRanked;
    return l10n.bulletinsPercent(PalmaresFormat.percent(value));
  }

  static String date(MaterialLocalizations dates, DateTime? value) =>
      value == null ? PalmaresFormat.dash : dates.formatCompactDate(value);

  /// « 8 déc. 2026, 10:12 » : la date d'une copie gardée.
  static String dateTime(BuildContext context, DateTime? value) {
    if (value == null) return PalmaresFormat.dash;
    final dates = MaterialLocalizations.of(context);
    final time = dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(value),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '${dates.formatMediumDate(value)}, $time';
  }
}
