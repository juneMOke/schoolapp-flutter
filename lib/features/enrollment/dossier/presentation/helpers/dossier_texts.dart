import 'package:school_app_flutter/core/helpers/initials_helper.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes calculés de l'écran (§7), sans widget : vérifiables seuls.
class DossierTexts {
  final AppLocalizations l10n;

  const DossierTexts(this.l10n);

  /// « NOM POST-NOM Prénom » (règle commune des noms).
  static String studentName(LocalStudent s) => PersonNameFormat.full(
    lastName: s.lastName,
    surname: s.surname,
    firstName: s.firstName,
  );

  static String parentName(LocalParent p) => PersonNameFormat.full(
    lastName: p.lastName,
    surname: p.surname,
    firstName: p.firstName,
  );

  /// Nom + Prénom ; sans prénom, le post-nom (R2).
  static String studentInitials(LocalStudent s) => InitialsHelper.initialsFrom(
    s.firstName.trim().isNotEmpty ? s.firstName : (s.surname ?? ''),
    s.lastName,
  );

  static String parentInitials(LocalParent p) =>
      InitialsHelper.initialsFrom(p.firstName, p.lastName);

  /// Âge révolu à [today] ; `null` sans date lisible.
  static int? ageOn(String dateOfBirth, DateTime today) {
    final born = DateTime.tryParse(dateOfBirth.trim());
    if (born == null) return null;
    var age = today.year - born.year;
    if (today.month < born.month ||
        (today.month == born.month && today.day < born.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }

  /// Le genre pour les accords (« né », « née », « Inscrite »).
  static String genderKey(OfflineGender g) =>
      g == OfflineGender.female ? 'female' : 'other';

  /// « 463 $ » : sans décimales quand le montant n'en porte pas.
  static String money(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));

  /// « 15h45 » (fr) / « 15:45 » (en), à l'heure de la tablette : un
  /// instant UTC (serveur) se convertit ici, au point d'affichage.
  String time(DateTime at) {
    final local = at.toLocal();
    return l10n.pdTime(
      local.hour.toString(),
      local.minute.toString().padLeft(2, '0'),
    );
  }

  /// « 5 septembre 2026 », le jour de la tablette. Une date sans heure
  /// (minuit local, `DateTime.parse('2026-09-02')`) ne change pas de jour.
  String longDate(DateTime at) => l10n.pdLongDate(at.toLocal());

  /// « 5 septembre 2026 à 15h45 », ou le jour seul.
  String when(DateTime at, {bool dateOnly = false}) =>
      dateOnly ? longDate(at) : l10n.pdDateTime(at.toLocal(), time(at));

  /// Le même jour de calendrier à l'heure de la tablette ?
  static bool sameLocalDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  /// « Arriérés 2025-2026 : 120 $ dus » ; sans libellé, « Arriérés :
  /// 120 $ dus ».
  String arrear(DossierArrear a) {
    final amount = money(a.remainingCents, a.currency);
    final label = a.label.trim();
    return label.isEmpty
        ? l10n.pdArrearsNoLabel(amount)
        : l10n.pdArrears(label, amount);
  }

  /// « — » quand le texte est vide.
  String orDash(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ? l10n.pdEmpty : v;
  }
}
