import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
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
    final months = (days / AppDimensions.finBillDaysPerMonth).round();
    return l10n.finBillAccountInMonths(months < 1 ? 1 : months);
  }

  /// « 300 $ », « 85 000 FC » ; les centimes seulement s'il y en a (maquette).
  static String money(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));

  /// « 20 $ et 46 000 FC ».
  static String bag(MoneyBag bag, AppLocalizations l10n) {
    final parts = [
      // Les dollars d'abord, comme partout.
      for (final m in [
        ...bag.withoutZeros.entries,
      ]..sort((a, b) => b.currency.compareTo(a.currency)))
        money(m.amountInCents, m.currency),
    ];
    if (parts.length < 2) return parts.join();
    return l10n.finBillAccountAnd(
      parts.sublist(0, parts.length - 1).join(', '),
      parts.last,
    );
  }

  /// « Frais d'inscription » → « Inscription », « Fournitures scolaires » →
  /// « Fournitures » : le nom court d'une étiquette (maquette).
  static String shortFee(String name) {
    final bare = name
        .trim()
        .replaceFirst(
          RegExp(
            r"^frais\s+(de\s+la\s+|de\s+l['’]|d['’]|des\s+|du\s+|de\s+)",
            caseSensitive: false,
          ),
          '',
        )
        .replaceFirst(
          RegExp(r'\s+(para)?scolaires?$', caseSensitive: false),
          '',
        );
    // « Frais scolaires » n'a pas de nom plus court.
    if (bare.isEmpty || bare.toLowerCase() == 'frais') return name;
    return bare[0].toUpperCase() + bare.substring(1);
  }
}
