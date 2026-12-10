import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_frise_view.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_pickers.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_picker_layout.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_provisional_banner.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_frise_data.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'une classe (spec §4.2) : titre, effectif et statut,
/// recherche et documents, listes Cycle › Niveau › Classe et
/// Trimestre / Période, frise, bandeau provisoire.
class ClassResultsBand extends StatelessWidget {
  final ClassResults results;
  final List<Widget> scopePickers;
  final Widget finder;
  final Widget actions;
  final ValueChanged<String> onCible;
  final VoidCallback? onOpenEntry;

  const ClassResultsBand({
    super.key,
    required this.results,
    required this.scopePickers,
    required this.finder,
    required this.actions,
    required this.onCible,
    this.onOpenEntry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = results.entete;
    final final_ = !header.provisoire;
    final badge = ResultsStatusTag(
      look: ResultsStatusLook(
        icon: final_ ? Icons.lock_outline : Icons.schedule,
        label: final_ ? l10n.rclBadgeFinal : l10n.rclBadgeProvisional,
        ink: final_ ? AppColors.vertSavane : AppColors.warningInk,
        soft: final_ ? AppColors.rtbClosedSoft : AppColors.rtbCurrentSoft,
      ),
    );
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.rclHeaderTitle(header.classe, header.cibleLibelle),
            style: AppTextStyles.pageTitle.copyWith(
              color: AppColors.bleuProfond,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXS),
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingXS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.rclHeaderSubtitle(
                header.niveau ?? '—',
                header.effectif,
                header.elevesClasses,
              ),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            badge,
          ],
        ),
      ],
    );
    final frise = results.frise;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < AppBreakpoints.classResultsCardsMax;
        final oneLine = width >= AppBreakpoints.classResultsFullMin;
        final tools = Row(
          children: [
            Expanded(child: finder),
            const SizedBox(width: AppDimensions.spacingS),
            actions,
          ],
        );
        return Container(
          decoration: ResultsPanel.decoration(
            radius: AppDimensions.rtbBannerRadius,
          ),
          padding: EdgeInsets.all(
            compact ? AppDimensions.spacingM : AppDimensions.spacingL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (oneLine)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: AppDimensions.spacingM),
                    SizedBox(
                      width:
                          AppDimensions.rclFinderWidth +
                          AppDimensions.rclDocButtonMinWidth +
                          AppDimensions.spacingM,
                      child: tools,
                    ),
                  ],
                )
              else ...[
                title,
                const SizedBox(height: AppDimensions.spacingM),
                if (compact) ...[
                  finder,
                  const SizedBox(height: AppDimensions.spacingS),
                  Align(alignment: Alignment.centerLeft, child: actions),
                ] else
                  tools,
              ],
              const SizedBox(height: AppDimensions.spacingM),
              ClassResultsPickersBlock(
                scope: scopePickers,
                time: ClassResultsTimePickers.of(
                  context,
                  header: header,
                  frise: frise,
                  onCible: onCible,
                ),
              ),
              if (frise.groupes.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.spacingM),
                ResultsFriseView(
                  groups: ResultsFriseData.groupsOf(l10n, frise),
                  flat: frise.isFlat,
                  selectedKey: header.cibleKey,
                  onPick: onCible,
                ),
              ],
              if (ClassResultsProvisionalBanner.shows(header)) ...[
                const SizedBox(height: AppDimensions.spacingM),
                ClassResultsProvisionalBanner(
                  header: header,
                  onOpenEntry: onOpenEntry,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
