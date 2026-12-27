import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et l'icône d'une pièce du dossier. Son nom vient du socle.
abstract final class StaffDocumentTexts {
  static String help(AppLocalizations l10n, StaffDocumentCode? code) =>
      switch (code) {
        StaffDocumentCode.identity => l10n.hrAgentHelpIdentity,
        StaffDocumentCode.diploma => l10n.hrAgentHelpDiploma,
        StaffDocumentCode.appointmentLetter => l10n.hrAgentHelpAppointment,
        StaffDocumentCode.decree => l10n.hrAgentHelpDecree,
        StaffDocumentCode.employmentContract => l10n.hrAgentHelpEmployment,
        StaffDocumentCode.serviceContract => l10n.hrAgentHelpService,
        null => '',
      };

  static IconData icon(StaffDocumentCode? code) => switch (code) {
    StaffDocumentCode.identity => Icons.badge_outlined,
    StaffDocumentCode.diploma => Icons.workspace_premium_outlined,
    StaffDocumentCode.appointmentLetter => Icons.mark_email_read_outlined,
    StaffDocumentCode.decree => Icons.account_balance_outlined,
    StaffDocumentCode.employmentContract => Icons.handshake_outlined,
    StaffDocumentCode.serviceContract => Icons.task_outlined,
    null => Icons.description_outlined,
  };

  /// « 4 juil. 2025 », le jour d'une pièce ; un tiret s'il ne se lit pas.
  static String day(AppLocalizations l10n, String capturedAt) {
    final at = DateTime.tryParse(capturedAt)?.toLocal();
    return at == null
        ? '—'
        : l10n.longDatePattern(
            at.day == 1 ? l10n.longDateFirstDay : '${at.day}',
            l10n.hrPresenceMonthShort('${at.month}'),
            '${at.year}',
          );
  }

  /// « 312 Ko », « 1,4 Mo ».
  static String size(AppLocalizations l10n, int bytes) {
    const kilo = 1024;
    if (bytes < kilo * kilo) {
      return l10n.staffAttachmentSizeKb('${(bytes / kilo).ceil()}');
    }
    final tenths = (bytes * 10 / (kilo * kilo)).round();
    return l10n.staffAttachmentSizeMb('${tenths ~/ 10}', '${tenths % 10}');
  }

  /// « Numérisée le 4 juil. 2025 », « Importée le … · diplome.pdf » ; refusée
  /// ou en attente de la fiche, elle le dit.
  static String details(
    AppLocalizations l10n,
    StaffDocument document, {
    required bool memberPending,
  }) {
    final day = StaffDocumentTexts.day(l10n, document.capturedAt);
    final name = document.fileName?.trim() ?? '';
    final text = switch (document.source) {
      StaffDocumentSource.import when name.isNotEmpty =>
        l10n.hrAgentDocumentImportedFile(day, name),
      StaffDocumentSource.import => l10n.hrAgentDocumentImported(day),
      _ => l10n.hrAgentDocumentScanned(day),
    };
    if (document.syncState == RecordSyncState.failed) {
      final refused = l10n.hrAgentDocumentRefused(text);
      final reason = document.syncError?.trim() ?? '';
      return reason.isEmpty
          ? refused
          : '$refused. ${l10n.staffDocumentRejected(reason)}';
    }
    return memberPending && document.syncState == RecordSyncState.pending
        ? '$text · ${l10n.staffDocumentWaitingMember}'
        : text;
  }
}
