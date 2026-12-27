import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_badge.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_format_buttons.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le statut d'un rapport (R8).
enum ClosingReportStatus {
  finalReport,

  /// Un jour passé qu'on n'a pas clôturé, et qui ne le sera jamais.
  notClosed,

  /// Une semaine ou un mois en cours.
  running,

  /// Une semaine ou un mois fini, dont une journée n'a jamais été clôturée.
  missed,
}

/// La barre de rapport de l'écran Clôture (B6). Le journalier
/// d'**aujourd'hui** reste verrouillé tant que la journée n'est pas clôturée
/// (R12, règle d'écran : le serveur, lui, servirait le fichier en
/// provisoire) ; celui d'un jour passé, l'hebdomadaire et le mensuel s'ouvrent
/// toujours, avec leur statut.
class ClosingReportBar extends StatelessWidget {
  /// « Rapport journalier », « Rapport hebdomadaire »…
  final String label;

  /// Le titre de la période, pour la ligne d'aide et la visionneuse.
  final String title;
  final String reportId;
  final ClosingReportStatus status;

  /// Les caisses à clôturer avant que le rapport s'ouvre ; `0` : il s'ouvre.
  final int lockedBy;

  /// Les écarts justifiés de la période.
  final int gaps;

  /// Sans réseau, le serveur ne compose rien.
  final bool online;

  const ClosingReportBar({
    super.key,
    required this.label,
    required this.title,
    required this.reportId,
    required this.status,
    this.lockedBy = 0,
    this.gaps = 0,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locked = lockedBy > 0;
    final mark = _Mark(locked: locked);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(label, style: AppTypography.titleSmall),
            if (!locked) _status(l10n),
          ],
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          locked
              ? (lockedBy == 1
                    ? l10n.treasuryReportLockedLast
                    : l10n.treasuryReportLockedAll)
              : [
                  title,
                  reportId,
                  if (gaps > 0) l10n.treasuryGapsJustified(gaps),
                ].join(' · '),
          style: AppTypography.bodySmall.copyWith(
            color: locked ? TreasuryTones.pending.ink : AppColors.textSecondary,
          ),
        ),
      ],
    );
    final end = locked
        ? Text(
            l10n.treasuryReportAfterClose,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        : ReportFormatButtons(
            key: ValueKey(reportId),
            reportId: reportId,
            title: title,
            labelled: true,
            enabled: online,
          );
    return TreasuryGlow(
      lit: !locked,
      color: AppColors.terreCuite,
      borderRadius: AppRadius.brLg,
      duration: AppMotion.treasuryReportGlow,
      times: 3,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          // Ouvert, il se réchauffe à gauche.
          gradient: locked
              ? null
              : const LinearGradient(
                  colors: [AppColors.treasuryNoteBg, AppColors.surfaceRaised],
                ),
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: locked ? AppColors.border : AppColors.treasuryOpeningBorder,
          ),
          boxShadow: TreasuryTones.cardShadow,
        ),
        child: TreasuryWindow.isNarrow(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  mark,
                  const SizedBox(height: AppSpacing.md),
                  words,
                  const SizedBox(height: AppSpacing.md),
                  end,
                ],
              )
            : Row(
                children: [
                  mark,
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: words),
                  const SizedBox(width: AppSpacing.md),
                  end,
                ],
              ),
      ),
    );
  }

  Widget _status(AppLocalizations l10n) {
    final done = status == ClosingReportStatus.finalReport;
    final tone = done ? TreasuryTones.inflow : TreasuryTones.pending;
    return TreasuryBadge(
      icon: done ? Icons.check : Icons.schedule,
      label: switch (status) {
        ClosingReportStatus.finalReport => l10n.treasuryReportFinal,
        ClosingReportStatus.notClosed => l10n.treasuryReportProvisionalDay,
        ClosingReportStatus.running => l10n.treasuryReportProvisionalPeriod,
        ClosingReportStatus.missed => l10n.treasuryReportProvisionalMissed,
      },
      ink: tone.ink,
      fill: tone.soft,
      border: tone.border,
    );
  }
}

/// Le cadenas gris, qui devient le document terre cuite au déverrouillage.
class _Mark extends StatelessWidget {
  final bool locked;

  const _Mark({required this.locked});

  @override
  Widget build(BuildContext context) => TreasuryPop(
    trigger: locked,
    child: Container(
      width: AppDimensions.minTouchTarget - AppSpacing.xs,
      height: AppDimensions.minTouchTarget - AppSpacing.xs,
      decoration: BoxDecoration(
        color: locked ? AppColors.surfaceAlt : AppColors.terreCuite,
        borderRadius: AppRadius.brMd,
      ),
      child: Icon(
        locked ? Icons.lock_outline : Icons.description_outlined,
        color: locked ? AppColors.textSecondary : AppColors.surfaceRaised,
      ),
    ),
  );
}
