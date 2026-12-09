import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_section.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_header_band.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_sections.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_offline_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le tableau de bord chargé : la note hors ligne, le bandeau, l'état vide ou
/// les sections, puis la Clôture (pour qui a le droit d'y toucher).
class ResultsDashboardContent extends StatelessWidget {
  final ResultsDashboardState state;
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;
  final GlobalKey closureKey;
  final ValueChanged<ResultsQuestion> onAsk;
  final VoidCallback onPalmares;
  final VoidCallback onGoToClosure;
  final void Function(ResultsStudentFilter filter, String title) onStudents;

  const ResultsDashboardContent({
    super.key,
    required this.state,
    required this.dashboard,
    required this.catalog,
    required this.closureKey,
    required this.onAsk,
    required this.onPalmares,
    required this.onGoToClosure,
    required this.onStudents,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canClose = PermissionGate.allowsAccess(context, kResultsCloseAccess);
    final canReopen = PermissionGate.allowsAccess(context, kPeriodReopenAccess);
    final header = dashboard.entete;
    final closeKey = header.saisieCibleKey;
    final closeCode = closeKey == null
        ? null
        : dashboard.caseOf(closeKey)?.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dashboard.cachedAt != null) ...[
          ResultsOfflineNote(at: dashboard.cachedAt!),
          const SizedBox(height: AppDimensions.spacingM),
        ],
        // La génération change à chaque réponse : les entrées rejouent.
        KeyedSubtree(
          key: ValueKey(state.generation),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsHeaderBand(
                dashboard: dashboard,
                catalog: catalog,
                onAsk: onAsk,
                onPalmares: onPalmares,
                closeCode: canClose ? closeCode : null,
                onGoToClosure: canClose ? onGoToClosure : null,
              ),
              const SizedBox(height: AppDimensions.spacingM),
              if (header.vide)
                EteeloEmptyResult(
                  medallionIcon: Icons.percent,
                  label: l10n.rtbEmptyTitle,
                  description: l10n.rtbEmptyMessage,
                  primaryAction: EteeloButton.secondary(
                    label: l10n.rtbEmptyAction,
                    icon: Icons.edit_outlined,
                    fullWidth: false,
                    onPressed: () => context.go(
                      AppRoutesNames.homeSubMenuPath(
                        MenuConstants.resultatsSaisieId,
                      ),
                    ),
                  ),
                  fullWidthCard: true,
                )
              else
                ResultsDashboardSections(
                  dashboard: dashboard,
                  onAsk: onAsk,
                  onPalmares: onPalmares,
                  onStudents: onStudents,
                  onClosure: canClose || canReopen ? onGoToClosure : null,
                ),
            ],
          ),
        ),
        if (!header.vide && (canClose || canReopen)) ...[
          const SizedBox(height: AppDimensions.spacingM),
          EteeloEntrance(
            index: 7,
            child: ResultsClosureSection(
              key: closureKey,
              academicYearId: state.academicYearId!,
              dashboard: dashboard,
              canClose: canClose,
              canReopen: canReopen,
              onChanged: () => context.read<ResultsDashboardCubit>().retry(),
            ),
          ),
        ],
      ],
    );
  }
}
