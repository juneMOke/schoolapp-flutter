import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dashboard/hr_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Dossiers administratifs » : la part de dossiers complets, et le chemin
/// vers ceux à compléter.
class HrDossiersPanel extends StatelessWidget {
  final HrDossierTotals dossiers;
  final VoidCallback onIncomplete;

  const HrDossiersPanel({
    super.key,
    required this.dossiers,
    required this.onIncomplete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = dossiers.complete + dossiers.incomplete;
    return ResultsPanel(
      icon: Icons.task_outlined,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.finDashCancelSoft,
      title: l10n.hrDashFilesTitle,
      subtitle: l10n.hrDashFilesHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                l10n.hrDashFilesPercent(
                  HrPersonnelLabels.percent(dossiers.complete, total),
                ),
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.tight),
                child: Text(
                  l10n.hrDashFilesDetail(dossiers.complete, total),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          HrBar(
            scale: total,
            height: AppDimensions.hrDossiersBarHeight,
            segments: [
              HrBarSegment(
                count: dossiers.complete,
                color: AppColors.vertSavane,
              ),
              HrBarSegment(
                count: dossiers.incomplete,
                color: AppColors.terreCuite,
                hatched: true,
              ),
            ],
          ),
          if (dossiers.incomplete > 0) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: EteeloButton.secondary(
                label: l10n.hrDashFilesSee(dossiers.incomplete),
                icon: Icons.grid_view_rounded,
                onPressed: onIncomplete,
                fullWidth: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
