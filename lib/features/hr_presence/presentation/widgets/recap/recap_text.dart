import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';

/// Les textes communs du récapitulatif : montants en centimes, jours, noms.
abstract final class RecapText {
  /// Des centimes d'une devise, sans « ,00 » inutile : « 3 218 $ ».
  static String money(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));

  static String minus(int cents, String currency) =>
      cents == 0 ? money(0, currency) : '− ${money(cents, currency)}';

  static String month(BuildContext context, String month) =>
      PresenceLabels.month(MaterialLocalizations.of(context), month);

  static String day(BuildContext context, String day) =>
      PresenceLabels.longDay(MaterialLocalizations.of(context), day);

  static String? moment(BuildContext context, String? iso) =>
      PresenceLabels.moment(MaterialLocalizations.of(context), iso);

  static String name(HrAttendanceAgent agent) => PersonNameFormat.full(
    lastName: agent.lastName,
    surname: agent.middleName,
    firstName: agent.firstName,
  );

  static String capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// Les montants d'un total, une devise après l'autre : jamais additionnés.
  static String amounts(
    HrAttendanceRecap recap,
    int Function(HrAttendanceRecapAmount amount) centsOf,
  ) => [
    for (final amount
        in recap.totals.amounts ?? const <HrAttendanceRecapAmount>[])
      money(centsOf(amount), amount.currency),
  ].join(' + ');
}
