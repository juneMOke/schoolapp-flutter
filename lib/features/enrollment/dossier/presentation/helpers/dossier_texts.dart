import 'package:school_app_flutter/core/helpers/initials_helper.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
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

  /// « 15h45 » (fr) / « 15:45 » (en).
  String time(DateTime at) =>
      l10n.pdTime(at.hour.toString(), at.minute.toString().padLeft(2, '0'));

  /// « 5 septembre 2026 à 15h45 », ou le jour seul.
  String when(DateTime at, {bool dateOnly = false}) =>
      dateOnly ? l10n.pdLongDate(at) : l10n.pdDateTime(at, time(at));

  /// « — » quand le texte est vide.
  String orDash(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ? l10n.pdEmpty : v;
  }
}
