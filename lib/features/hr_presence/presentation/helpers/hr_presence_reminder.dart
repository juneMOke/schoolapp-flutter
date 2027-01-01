import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Le rappel à un agent : WhatsApp ouvert sur un message prérempli, que la
/// personne relit et envoie elle-même. Rien ne part au serveur, et l'écran
/// ne dit jamais « envoyé ».
abstract final class HrPresenceReminder {
  /// `null` sans numéro complet : le bouton ne s'affiche pas.
  static Uri? uriFor({required String? phone, required String message}) {
    if (phone == null || !PhoneNumberFormat.isValid(phone)) return null;
    final digits = PhoneNumberFormat.canonicalE164(phone).replaceAll('+', '');
    return Uri.https(AppConstants.whatsappHost, '/$digits', {'text': message});
  }

  /// Le mois en clair quand il est affiché et qu'il porte un incident ; sinon
  /// un simple rappel du pointage.
  static String message(
    AppLocalizations l10n, {
    required String name,
    required String school,
    String monthLabel = '',
    HrAttendanceAgentMonth? month,
  }) {
    final incidents = month?.incidents ?? const [];
    if (month == null || incidents.isEmpty) {
      return l10n.hrPresFileRemindPlain(name, school).trim();
    }
    return l10n
        .hrPresFileRemindMessage(
          name,
          monthLabel,
          month.kpis.late,
          month.kpis.absences,
          incidents.where((day) => !day.isJustified).length,
          school,
        )
        .trim();
  }

  /// Faux si l'appareil n'a rien ouvert.
  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
