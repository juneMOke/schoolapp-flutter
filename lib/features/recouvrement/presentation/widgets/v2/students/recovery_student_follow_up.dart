import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le suivi d'un élève de la liste (Recouvrement v3) : sa marque « à
/// renvoyer » active, sa promesse vivante, et sa dernière relance de l'année.
/// Rien sans aucun des trois.
class RecoveryStudentFollowUp extends StatelessWidget {
  final RecoveryStudentRow row;

  const RecoveryStudentFollowUp({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = <(String, Color)>[];
    final markedAt = row.markedAt;
    if (row.marked) {
      final day = markedAt == null ? null : formatLocalDay(markedAt);
      final by = row.markedBy?.trim();
      lines.add((
        switch ((day, by)) {
          (final String d, final String b) when b.isNotEmpty =>
            l10n.recoveryStudentsMarkedOnBy(d, b),
          (final String d, _) => l10n.recoveryStudentsMarkedOn(d),
          _ => l10n.recoveryStudentsMarked,
        },
        DashboardTones.encreLisible(DashboardSense.marque),
      ));
    }
    if (row.promise case final promise?) {
      lines.add(switch (promise.state) {
        PaymentPromiseState.inForce => (
          l10n.recoveryPromiseFor(formatLocalDay(promise.promisedFor)),
          DashboardTones.encreLisible(DashboardSense.attente),
        ),
        PaymentPromiseState.broken => (
          l10n.recoveryPromiseStateBroken,
          DashboardTones.encreLisible(DashboardSense.manquant),
        ),
        PaymentPromiseState.kept => (
          l10n.recoveryStudentsPromiseKept,
          DashboardTones.encreLisible(DashboardSense.encaisse),
        ),
      });
    }
    if (row.lastReminderAt case final at?) {
      lines.add((
        l10n.recoveryStudentsReminded(formatLocalDay(at), row.reminderCount),
        AppColors.textSecondary,
      ));
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (text, ink) in lines)
          EteeloOverflowText(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
