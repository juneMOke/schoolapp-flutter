import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_figures.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du tableau de bord v2 (R1, R3, R4) : le titre et ses boutons,
/// la frise de l'année, les quatre chiffres de l'école, les trois onglets. Il
/// reste le même quel que soit le filtre des onglets.
class ResultsHero extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ResultsTab tab;
  final ValueChanged<ResultsTab> onTab;
  final ValueChanged<String> onCible;

  /// `null` : sans droit d'ouvrir la page.
  final VoidCallback? onPalmares;
  final VoidCallback? onDocuments;
  final VoidCallback? onClose;

  const ResultsHero({
    super.key,
    required this.dashboard,
    required this.tab,
    required this.onTab,
    required this.onCible,
    this.onPalmares,
    this.onDocuments,
    this.onClose,
  });

  /// La disposition étroite se mesure sur la fenêtre (spec §04.1).
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final head = _Head(dashboard: dashboard, narrow: narrow);
    final actions = _actions(context);
    const gap = SizedBox(height: AppDimensions.rdHeroGap - 1);
    return EtRiseIn(
      duration: AppMotion.emphasis,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowRaised,
        ),
        child: KubaBanner(
          stripe: false,
          goldFilet: true,
          side: narrow ? AppSpacing.lg : AppDimensions.rdSide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppDimensions.rdHeroTop),
              if (narrow) ...[
                head,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: actions,
                  ),
                ],
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: head),
                    const SizedBox(width: AppSpacing.lg),
                    for (final (i, action) in actions.indexed) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      action,
                    ],
                  ],
                ),
              gap,
              ResultsHeroFrise(
                frises: dashboard.ecole?.frises ?? dashboard.frises,
                // Le temps choisi ne compte que pour les statistiques.
                selectedKey: tab == ResultsTab.stats
                    ? dashboard.entete.cibleKey
                    : null,
                onPick: onCible,
              ),
              gap,
              ResultsHeroFigures(dashboard: dashboard),
              gap,
              ResultsHeroTabs(
                selected: tab,
                toComplete: dashboard.ecole?.remplissage == null
                    ? 0
                    : dashboard.ecole!.remplissage!.classes -
                          dashboard.ecole!.remplissage!.ready,
                short: narrow,
                onSelected: onTab,
              ),
              const SizedBox(height: AppSpacing.xs / 2),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = pointerTarget(context, AppDimensions.rdHeroButton);
    final code = dashboard.entete.saisieCibleKey == null
        ? null
        : dashboard.caseOf(dashboard.entete.saisieCibleKey!)?.code;
    return [
      if (onPalmares != null)
        KubaBannerAction(
          label: l10n.rtbPalmares,
          icon: Icons.workspace_premium_outlined,
          fill: AppColors.orDoux,
          ink: AppColors.bleuProfond,
          height: height,
          onPressed: onPalmares,
        ),
      if (onDocuments != null)
        KubaBannerAction(
          label: l10n.rdDocuments,
          icon: Icons.print_outlined,
          height: height,
          onPressed: onDocuments,
        ),
      if (onClose != null && code != null)
        KubaBannerAction(
          label: l10n.rtbCloseCode(code),
          icon: Icons.lock_outline_rounded,
          height: height,
          onPressed: onClose,
        ),
    ];
  }
}

class _Head extends StatelessWidget {
  final ResultsDashboard dashboard;
  final bool narrow;

  const _Head({required this.dashboard, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.rdEyebrow(header.anneeScolaire),
          style: AppTypography.resultsBannerControl.copyWith(
            color: AppColors.orDoux,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            l10n.subMenuDashboard,
            style:
                (narrow
                        ? AppTypography.rdHeroTitleCompact
                        : AppTypography.rdHeroTitle)
                    .copyWith(color: AppColors.kubaBannerOn),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _status(context, l10n),
          style: AppTypography.resultsBannerText.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
    );
  }

  String _status(BuildContext context, AppLocalizations l10n) {
    final header = dashboard.entete;
    final day = DateTime.tryParse(header.aujourdhui ?? '');
    final rhythms = {
      for (final f in dashboard.ecole?.frises ?? dashboard.frises) f.rythme,
    };
    final base = l10n.rdStatus(
      day == null
          ? header.aujourdhui ?? '—'
          : ResultsFormat.longDay(context, day),
      rhythms.length > 1
          ? l10n.rdMixedRhythms
          : switch (rhythms.firstOrNull) {
              ResultsRythme.semester => l10n.rdSemesters,
              ResultsRythme.etape => l10n.rdSteps,
              _ => l10n.rdTrimesters,
            },
      header.seuil,
    );
    final code = dashboard.ecole?.remplissage?.code ?? '';
    return code.isEmpty ? base : l10n.rdStatusEntry(base, code);
  }
}
