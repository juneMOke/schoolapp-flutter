import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/suspension_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// B2 (Q5) : « Désactivé depuis le {date} · {motif} », avec « Réactiver »
/// pour qui en a le droit.
class DossierDeactivatedBanner extends StatelessWidget {
  final DossierSuspension suspension;
  final VoidCallback? onReactivate;

  const DossierDeactivatedBanner({
    super.key,
    required this.suspension,
    this.onReactivate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final raw = (suspension.reason ?? '').trim();
    final reason = [
      if (raw.isNotEmpty) SuspensionReason.fromWire(raw)?.label(l10n) ?? raw,
      if ((suspension.precision ?? '').trim().isNotEmpty)
        suspension.precision!.trim(),
    ].join(' — ');
    // Le jour de la tablette : `since` est un instant UTC.
    final since = suspension.since.toLocal();
    final text = reason.isEmpty
        ? l10n.pdDeactivatedSince(since)
        : l10n.pdDeactivatedSinceReason(since, reason);
    final reactivate = onReactivate;
    return _Banner(
      icon: Icons.person_remove_outlined,
      ink: AppColors.gestureNeutral,
      fill: AppColors.gestureNeutralSoft,
      text: text,
      action: reactivate == null
          ? null
          : EteeloButton.success(
              label: l10n.pdReactivate,
              icon: Icons.person_add_alt_outlined,
              size: EteeloButtonSize.regular,
              fullWidth: false,
              onPressed: reactivate,
            ),
    );
  }
}

/// B4 : une écriture de cette tablette attend le serveur ; ou le serveur l'a
/// refusée (Q6, « À corriger »).
class DossierSyncBanner extends StatelessWidget {
  final bool pending;
  final String? error;

  /// Ouvre « Parents et tuteurs » quand le refus s'y corrige ; `null` sans
  /// le droit de modifier.
  final VoidCallback? onFixGuardians;

  const DossierSyncBanner({
    super.key,
    required this.pending,
    this.error,
    this.onFixGuardians,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = this.error;
    if (error != null && error.trim().isNotEmpty) {
      final fix = onFixGuardians;
      return _Banner(
        icon: Icons.sync_problem_outlined,
        ink: AppColors.error,
        fill: AppColors.gestureDangerSoft,
        // Le refus connu dit quoi corriger ; un autre, le texte générique.
        text: switch (error) {
          DossierRefusal.firstSchoolingWithPreviousYear =>
            l10n.dossierRefusalFirstSchooling,
          DossierRefusal.duplicateGuardian =>
            l10n.dossierRefusalDuplicateGuardian,
          DossierRefusal.sharedPhone => l10n.dossierRefusalSharedPhone,
          _ => l10n.pdSyncError,
        },
        action: fix == null || !DossierRefusal.guardians.contains(error)
            ? null
            : EteeloButton.secondary(
                label: l10n.pdFixGuardians,
                icon: Icons.edit_outlined,
                size: EteeloButtonSize.regular,
                fullWidth: false,
                onPressed: fix,
              ),
      );
    }
    if (!pending) return const SizedBox.shrink();
    return _Banner(
      icon: Icons.cloud_upload_outlined,
      ink: AppColors.gestureWarn,
      fill: AppColors.gestureWarnSoft,
      text: l10n.pdPendingSync,
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final Color fill;
  final String text;
  final Widget? action;

  const _Banner({
    required this.icon,
    required this.ink,
    required this.fill,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brMd),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: PdDim.sectionGlyph, color: ink),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  text,
                  style: AppTypography.bodyMedium.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          ?action,
        ],
      ),
    );
  }
}
