import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Suivi de la réinscription (R31), seulement avec le module Réinscription :
/// barre du taux, réinscrits / pas encore (ou non) réinscrits / ajournés, la
/// date du passage en « Non réinscrit », l'export des élèves en attente.
class EnrollmentReenrollmentSection extends StatelessWidget {
  final ReenrollmentProgress progress;
  final VoidCallback? onOpenReenrollment;

  const EnrollmentReenrollmentSection({
    super.key,
    required this.progress,
    this.onOpenReenrollment,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = progress;
    final deadline = DateTime.tryParse(p.deadline ?? '');
    final deadlineLabel = deadline == null
        ? null
        : formatLongDay(deadline, l10n);
    final after = p.deadlinePassed;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.reinscTitle, style: AppTypography.titleSmall),
                  Text(
                    l10n.reinscSubtitle(p.previousAcademicYearName),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (onOpenReenrollment != null)
                EteeloButton.ghost(
                  label: l10n.reinscOpen,
                  icon: Icons.arrow_forward_rounded,
                  fullWidth: false,
                  onPressed: onOpenReenrollment,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: AppRadius.brPill,
            child: LinearProgressIndicator(
              value: (p.ratePercent.clamp(0, 100)) / 100,
              minHeight: 8,
              backgroundColor: AppColors.surfaceAlt,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.reinscRate(p.ratePercent),
            textAlign: TextAlign.end,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              _Figure(
                label: l10n.reinscReenrolled,
                value: p.reenrolled,
                caption: l10n.reinscReenrolledOf(p.expected),
              ),
              _Figure(
                label: after ? l10n.reinscNotReenrolled : l10n.reinscPending,
                value: after ? p.notReenrolled : p.pending,
              ),
              if (p.adjourned > 0)
                _Figure(
                  label: l10n.reinscAdjourned,
                  value: p.adjourned,
                  caption: l10n.reinscAdjournedHint,
                ),
            ],
          ),
          if (deadlineLabel != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              after
                  ? l10n.reinscDeadlinePassed(deadlineLabel)
                  : l10n.reinscDeadlineNote(deadlineLabel),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (p.pending + p.notReenrolled + p.adjourned > 0) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: EteeloButton.secondary(
                label: l10n.reinscPendingExcel,
                icon: Icons.table_chart_outlined,
                fullWidth: false,
                onPressed: () => _exportPending(context, l10n),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _exportPending(BuildContext context, AppLocalizations l10n) =>
      showEteeloAdaptiveDialog<void>(
        context: context,
        builder: (_) => CashReportViewer(
          reportId: l10n.reinscPendingExportTitle,
          title: l10n.reinscPendingExportTitle,
          initialFormat: CashReportFormat.xlsx,
          errorBuilder: (failure, retry) =>
              StudentDirectoryErrorState(failure: failure, onRetry: retry),
          loader: (_) =>
              getIt<EnrollmentDirectoryRepository>().pendingReenrollmentXlsx(),
        ),
      );
}

class _Figure extends StatelessWidget {
  final String label;
  final int value;
  final String? caption;

  const _Figure({required this.label, required this.value, this.caption});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 180),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text('$value', style: AppTypography.titleMedium),
        if (caption != null)
          Text(
            caption!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    ),
  );
}
