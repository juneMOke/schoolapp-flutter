import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots communs de la Fiche individuelle et de la fenêtre d'un agent.
abstract final class HrPresenceFileLabels {
  /// « NOM POST-NOM ».
  static String family(HrAttendanceAgent agent) => PersonNameFormat.family(
    lastName: agent.lastName,
    surname: agent.middleName,
  );

  static String given(HrAttendanceAgent agent) =>
      PersonNameFormat.given(agent.firstName);

  static String fullName(HrAttendanceAgent agent) => PersonNameFormat.full(
    lastName: agent.lastName,
    surname: agent.middleName,
    firstName: agent.firstName,
  );

  /// « Secrétaire · Administratif ».
  static String role(AppLocalizations l10n, HrAttendanceAgent agent) => [
    agent.jobTitle?.trim() ?? '',
    if (agent.category case final category?)
      StaffLabels.category(l10n, category),
  ].where((part) => part.isNotEmpty).join(' · ');

  /// La règle d'un profil, en quelques mots.
  static String rule(AppLocalizations l10n, PresenceProfile profile) =>
      switch (profile) {
        PresenceProfile.notEvaluated => l10n.hrPresFileRuleNotEvaluated,
        PresenceProfile.absentee => l10n.hrPresFileRuleAbsentee,
        PresenceProfile.late => l10n.hrPresFileRuleLate,
        PresenceProfile.exemplary => l10n.hrPresFileRuleExemplary,
        PresenceProfile.regular => l10n.hrPresFileRuleRegular,
      };

  /// « Septembre 2026 », en tête de ligne.
  static String monthTitle(MaterialLocalizations dates, String month) =>
      capitalized(PresenceLabels.month(dates, month));

  static String capitalized(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  /// « sept. ».
  static String shortMonth(AppLocalizations l10n, String month) =>
      l10n.hrPresenceMonthShort('${int.parse(month.substring(5))}');

  /// « 2026–2027 ».
  static String year(String name) => name.replaceAll('-', '–');
}
