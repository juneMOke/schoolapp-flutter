import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/pending_sync_badge.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_facts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// « 120 USD · 45 000 FC » : une devise après l'autre, jamais additionnées.
String studentFileMoney(MoneyBag bag) =>
    bag.entries.map(MoneyFormat.format).join(' · ');

/// Un numéro qui lance l'appel (I8).
class StudentFilePhoneLink extends StatelessWidget {
  final String phone;
  final TextStyle? style;

  const StudentFilePhoneLink({super.key, required this.phone, this.style});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      link: true,
      label: l10n.studentFileCallNumber(phone),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => launchUrl(Uri(scheme: 'tel', path: phone)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
          child: Align(
            widthFactor: 1,
            alignment: Alignment.centerLeft,
            child: Text(
              phone,
              style: (style ?? studentFileValueStyle()).copyWith(
                color: AppColors.bleuArdoise,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// B · Bande d'informations (V4) : Statut · Élève · Âge · Tuteur principal
/// · Reste dû, en petites capitales grises sur valeurs en gras ; passe à la
/// ligne quand la place manque.
class StudentFileInfoBand extends StatelessWidget {
  final StudentFileStatus status;
  final DateTime? suspendedOn;
  final bool former;
  final int? age;
  final String? guardianPhone;
  final VoidCallback? onAddGuardian;
  final MoneyBag arrears;
  final String? previousYear;

  /// Une modification faite hors ligne attend l'envoi (Q4).
  final bool pendingSync;

  const StudentFileInfoBand({
    super.key,
    required this.status,
    required this.former,
    required this.age,
    required this.guardianPhone,
    required this.arrears,
    this.suspendedOn,
    this.onAddGuardian,
    this.previousYear,
    this.pendingSync = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = studentFileValueStyle();
    final (statusText, statusColor) = switch (status) {
      StudentFileStatus.confirmed => (
        l10n.studentFileStatusConfirmed,
        AppColors.success,
      ),
      StudentFileStatus.toComplete => (
        l10n.studentFileStatusToComplete,
        AppColors.warningInk,
      ),
      StudentFileStatus.suspended => (
        suspendedOn == null
            ? l10n.studentFileStatusToComplete
            : l10n.studentFileStatusSuspended(suspendedOn!),
        AppColors.textMuted,
      ),
    };
    final phone = guardianPhone;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.md,
        children: [
          _item(
            l10n.studentFileBandStatus,
            Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(statusText, style: value.copyWith(color: statusColor)),
                if (pendingSync) const PendingSyncBadge(),
              ],
            ),
          ),
          _item(
            l10n.studentFileBandStudent,
            Text(former ? l10n.dirTypeFormer : l10n.dirTypeNew, style: value),
          ),
          _item(
            l10n.studentFileBandAge,
            Text(
              age == null ? '—' : l10n.studentFileAgeYears(age!),
              style: value,
            ),
          ),
          _item(
            l10n.studentFileBandGuardian,
            phone != null
                ? StudentFilePhoneLink(phone: phone)
                : StudentFileToCompleteTag(
                    label: l10n.studentFileBandGuardianNone,
                    onTap: onAddGuardian,
                  ),
          ),
          if (arrears.isNotEmpty)
            _item(
              previousYear == null
                  ? l10n.studentFileBandArrearsNoYear
                  : l10n.studentFileBandArrears(previousYear!),
              Text(
                studentFileMoney(arrears),
                style: value.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _item(String label, Widget value) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label.toUpperCase(), style: studentFileLabelStyle()),
      const SizedBox(height: AppSpacing.xs),
      value,
    ],
  );
}

/// Le texte de l'encadré, mis à part pour la lisibilité de l'appel.
TextStyle studentFileCalloutStyle() =>
    AppTypography.bodySmall.copyWith(color: AppColors.textPrimary);
