import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/branches/palmares_branches_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/by_class/palmares_by_class_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/leaders/palmares_leaders_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_band.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_documents.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_tabs.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Sous l'en-tête : chargement, erreur, ou le bandeau, les onglets et
/// l'onglet ouvert.
class PalmaresHomeBody extends StatelessWidget {
  const PalmaresHomeBody({super.key});

  void _ask(BuildContext context, ResultsQuestion question) {
    final cubit = context.read<PalmaresProclamationCubit>();
    final year = cubit.state.academicYearId;
    if (year == null) return;
    unawaited(cubit.load(year, question));
  }

  void _openEntry(BuildContext context) => context.go(
    AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
  );

  void _print(
    BuildContext context,
    PalmaresProclamation p,
    ResultsQuestion question,
    CashReportFormat format,
  ) {
    final year = context.read<PalmaresProclamationCubit>().state.academicYearId;
    if (year == null) return;
    final l10n = AppLocalizations.of(context)!;
    final header = p.entete.base;
    unawaited(
      openPalmaresProclamation(
        context,
        academicYearId: year,
        question: question,
        title: l10n.rplHeaderTitle(header.scopeLibelle, header.cibleLibelle),
        format: format,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canEnter = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsGradeEnter]),
    );
    final showLeaders = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsStatsRead]),
    );
    return BlocBuilder<ClassroomOfflineBloc, ClassroomOfflineState>(
      buildWhen: (p, c) => p.classrooms != c.classrooms,
      builder: (context, rooms) {
        final year = context.watch<AcademicYearContextBloc>().state.context;
        final catalog = ResultsScopeCatalog.of(year, rooms.classrooms);
        return BlocBuilder<
          PalmaresProclamationCubit,
          PalmaresProclamationState
        >(
          builder: (context, state) {
            final p = state.proclamation;
            if (p == null) {
              if (state.status == PalmaresLoadStatus.failure) {
                return ResultsDashboardErrorState(
                  failure: state.failure!,
                  onRetry: context.read<PalmaresProclamationCubit>().retry,
                );
              }
              return const ResultsDashboardSkeleton();
            }
            final question = p.entete.base.question;
            final single = p.blocs.length == 1 ? p.blocs.single : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Le bandeau monte à l'arrivée ; la frise suit (§4.10).
                EteeloEntrance(
                  index: 0,
                  duration: AppMotion.entranceSlow,
                  child: PalmaresBand(
                    proclamation: p,
                    catalog: catalog,
                    onAsk: (q) => _ask(context, q),
                    onPrint: () =>
                        _print(context, p, question, CashReportFormat.pdf),
                    onExcel: () =>
                        _print(context, p, question, CashReportFormat.xlsx),
                    onCeremony:
                        question.scope == ResultsScope.classroom &&
                            single != null &&
                            single.classes.isNotEmpty
                        ? () => openPalmaresCeremony(context, p, single)
                        : null,
                    onOpenEntry: canEnter ? () => _openEntry(context) : null,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingL),
                BlocBuilder<PalmaresViewCubit, PalmaresViewState>(
                  builder: (context, view) {
                    final tab = view.tab == PalmaresTab.leaders && !showLeaders
                        ? PalmaresTab.byClass
                        : view.tab;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PalmaresTabs(
                          value: tab,
                          showLeaders: showLeaders,
                          onChanged: context.read<PalmaresViewCubit>().open,
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        // Une autre vue, ou une autre question : le contenu
                        // rejoue son arrivée (podium, groupes, lignes).
                        KeyedSubtree(
                          key: ValueKey((tab, question)),
                          child: EteeloEntrance(
                            index: 1,
                            child: _tab(context, l10n, p, tab, view, canEnter),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _tab(
    BuildContext context,
    AppLocalizations l10n,
    PalmaresProclamation p,
    PalmaresTab tab,
    PalmaresViewState view,
    bool canEnter,
  ) {
    final header = p.entete.base;
    if (header.effectif == 0 || p.blocs.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.rplEmptyScopeTitle,
        description: l10n.rplEmptyScopeMessage,
        medallionIcon: Icons.groups_outlined,
      );
    }
    if (header.elevesClasses == 0) {
      return EteeloEmptyResult(
        label: l10n.rplEmptyRankedTitle,
        description: l10n.rplEmptyRankedMessage(header.cibleLibelle),
        medallionIcon: Icons.edit_note_outlined,
        primaryAction: canEnter
            ? FilledButton(
                onPressed: () => _openEntry(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                ),
                child: Text(l10n.rplOpenEntry),
              )
            : null,
      );
    }
    final year = context.read<PalmaresProclamationCubit>().state.academicYearId;
    return switch (tab) {
      PalmaresTab.byClass => PalmaresByClassTab(
        proclamation: p,
        onPrint: (b) => _print(
          context,
          p,
          ResultsQuestion(
            cibleKey: header.cibleKey,
            scope: ResultsScope.classroom,
            scopeId: b.classroomId,
          ),
          CashReportFormat.pdf,
        ),
        onCeremony: (b) => openPalmaresCeremony(context, p, b),
      ),
      PalmaresTab.grid => PalmaresGridTab(
        proclamation: p,
        classroomId: view.gridClassroomId,
        onClassroom: context.read<PalmaresViewCubit>().showGrid,
      ),
      PalmaresTab.leaders => PalmaresLeadersTab(
        academicYearId: year ?? '',
        proclamation: p,
      ),
      PalmaresTab.branches => PalmaresBranchesTab(
        academicYearId: year ?? '',
        proclamation: p,
        onShowGrid: context.read<PalmaresViewCubit>().showGrid,
      ),
    };
  }
}
