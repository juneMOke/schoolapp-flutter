import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_documents_link.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_palmares_link.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closing_tab.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_filling_tab.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_offline_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_stats_tab.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le tableau de bord chargé : le bandeau, puis l'onglet choisi, qui arrive
/// dans le sens du parcours (M2).
class ResultsDashboardContent extends StatefulWidget {
  final ResultsDashboardState state;
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;

  const ResultsDashboardContent({
    super.key,
    required this.state,
    required this.dashboard,
    required this.catalog,
    required this.onAsk,
  });

  /// R4 : le Remplissage tant qu'une étape se saisit, sinon les Statistiques.
  static ResultsTab defaultTab(ResultsDashboard dashboard) =>
      dashboard.entete.saisieCibleKey != null ||
          dashboard.ecole?.remplissage != null
      ? ResultsTab.filling
      : ResultsTab.stats;

  @override
  State<ResultsDashboardContent> createState() =>
      _ResultsDashboardContentState();
}

class _ResultsDashboardContentState extends State<ResultsDashboardContent> {
  ResultsTab? _shown;
  bool _forward = true;

  @override
  Widget build(BuildContext context) {
    final dashboard = widget.dashboard;
    final tab =
        context.watch<ResultsTabCubit>().state ??
        ResultsDashboardContent.defaultTab(dashboard);
    if (_shown != null && _shown != tab) _forward = tab.index > _shown!.index;
    _shown = tab;
    final select = context.read<ResultsTabCubit>().select;
    final canClose = PermissionGate.allowsAccess(context, kResultsCloseAccess);
    final canRead = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsResultRead]),
    );
    final question = dashboard.entete.question;
    // Le bandeau et la clôture parlent de toute l'école.
    return ResultsUnitScope(
      stages: ResultsFrise.allStages(
        dashboard.ecole?.frises ?? dashboard.frises,
      ),
      child: ResultsBoardText(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dashboard.cachedAt != null) ...[
              ResultsOfflineNote(
                at: dashboard.cachedAt!,
                updating: widget.state.status == ResultsDashboardStatus.loading,
              ),
              const SizedBox(height: AppDimensions.rdTilePad),
            ],
            ResultsHero(
              dashboard: dashboard,
              tab: tab,
              onTab: select,
              onCible: (key) {
                select(ResultsTab.stats);
                widget.onAsk(question.withCible(key));
              },
              onPalmares: canRead
                  ? () => openPalmaresPage(context, question)
                  : null,
              onDocuments: canRead ? () => openDocumentsPage(context) : null,
              onClose: canClose ? () => select(ResultsTab.closing) : null,
            ),
            const SizedBox(height: AppDimensions.rdHeroGap),
            if (dashboard.entete.vide)
              _empty(context)
            else
              EtStepSwitcher(
                stepKey: tab,
                forward: _forward,
                child: switch (tab) {
                  ResultsTab.filling => ResultsFillingTab(
                    academicYearId: widget.state.academicYearId!,
                    question: widget.state.question.scope == question.scope
                        ? question
                        : widget.state.question,
                    catalog: widget.catalog,
                    onAsk: widget.onAsk,
                  ),
                  ResultsTab.stats => ResultsStatsTab(
                    dashboard: dashboard,
                    catalog: widget.catalog,
                    onAsk: widget.onAsk,
                    onPalmares: canRead
                        ? () => openPalmaresPage(context, question)
                        : null,
                  ),
                  ResultsTab.closing => ResultsClosingTab(
                    academicYearId: widget.state.academicYearId!,
                    dashboard: dashboard,
                    onPalmares: canRead
                        ? (key) => openPalmaresPage(
                            context,
                            ResultsQuestion(cibleKey: key),
                          )
                        : null,
                    onReports: canRead
                        ? (key) => openDocumentsPage(
                            context,
                            choice: ResultDocumentChoice(cibleKey: key),
                          )
                        : null,
                  ),
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canEnter = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsGradeEnter]),
    );
    return EteeloEmptyResult(
      medallionIcon: Icons.percent,
      label: l10n.rtbEmptyTitle,
      description: l10n.rtbEmptyMessage,
      primaryAction: canEnter
          ? EteeloButton.primary(
              label: l10n.rtbEmptyAction,
              icon: Icons.edit_outlined,
              fullWidth: false,
              onPressed: () => context.go(
                AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
              ),
            )
          : null,
      fullWidthCard: true,
    );
  }
}
