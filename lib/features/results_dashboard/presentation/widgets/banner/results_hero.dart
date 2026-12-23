import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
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
      ResultsHeroFrame.isNarrow(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsHeroFrame(
      head: ResultsHeroHead(
        eyebrow: l10n.rdEyebrow(dashboard.entete.anneeScolaire),
        title: l10n.subMenuDashboard,
        status: _status(context, l10n),
      ),
      actions: _actions(context),
      blocks: [
        ResultsHeroFrise(
          frises: dashboard.ecole?.frises ?? dashboard.frises,
          // Le temps choisi ne compte que pour les statistiques.
          selectedKey: tab == ResultsTab.stats
              ? dashboard.entete.cibleKey
              : null,
          onPick: onCible,
        ),
        ResultsHeroFigures(dashboard: dashboard),
        ResultsHeroTabs(
          selected: tab,
          toComplete: dashboard.ecole?.remplissage == null
              ? 0
              : dashboard.ecole!.remplissage!.classes -
                    dashboard.ecole!.remplissage!.ready,
          onSelected: onTab,
        ),
      ],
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
