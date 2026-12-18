import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes du compte de l'élève : dates courtes (« 1er sept. »), délais
/// (« dans 4 mois »), montants.
abstract final class AccountText {
  /// Un jour `yyyy-MM-dd` lu brut, sans fuseau ; `null` s'il ne se lit pas.
  static DateTime? dayOf(String? iso) {
    if (iso == null || iso.length < 10) return null;
    final d = DateTime.tryParse(iso.substring(0, 10));
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  /// « 1er sept. », « 15 janv. ».
  static String shortDay(DateTime day, AppLocalizations l10n) {
    final month = l10n.finBillAccountMonthAbbr(day);
    final d = day.day == 1 ? l10n.longDateFirstDay : '${day.day}';
    return '$d $month';
  }

  /// « jeudi 3 septembre 2026 ».
  static String weekdayLong(DateTime day, AppLocalizations l10n) =>
      l10n.finBillAccountWeekdayLong(day);

  /// « 14:45 ».
  static String time(DateTime at, AppLocalizations l10n) =>
      l10n.finBillAccountClock(at);

  /// « dans 12 jours » sous un mois, puis « dans 4 mois ».
  static String until(DateTime day, DateTime today, AppLocalizations l10n) {
    final days = day.difference(today).inDays;
    if (days < 31) return l10n.finBillAccountInDays(days < 0 ? 0 : days);
    final months =
        (day.year - today.year) * 12 +
        day.month -
        today.month -
        (day.day < today.day ? 1 : 0);
    return l10n.finBillAccountInMonths(months < 1 ? 1 : months);
  }

  /// « 300 $ », « 85 000 FC » ; les centimes seulement s'il y en a (maquette).
  static String money(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));
}
