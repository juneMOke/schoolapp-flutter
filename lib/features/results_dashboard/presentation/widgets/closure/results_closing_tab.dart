import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closing_palmares.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_section.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Clôture & palmarès » (R16, R19) : la clôture, réservée à qui
/// clôt ou rouvre, puis l'aperçu du palmarès.
class ResultsClosingTab extends StatelessWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;
  final ValueChanged<String>? onPalmares;
  final ValueChanged<String>? onReports;

  const ResultsClosingTab({
    super.key,
    required this.academicYearId,
    required this.dashboard,
    required this.onPalmares,
    required this.onReports,
  });

  @override
  Widget build(BuildContext context) {
    final canClose = PermissionGate.allowsAccess(context, kResultsCloseAccess);
    final canReopen = PermissionGate.allowsAccess(context, kPeriodReopenAccess);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!canClose && !canReopen)
          EteeloEmptyResult(
            medallionIcon: Icons.lock_outline_rounded,
            label: l10n.rdClosingReservedTitle,
            description: l10n.rdClosingReservedText(
              ResultsUnitScope.of(context),
            ),
            fullWidthCard: true,
          )
        else
          ResultsClosureSection(
            academicYearId: academicYearId,
            dashboard: dashboard,
            canClose: canClose,
            canReopen: canReopen,
            onPalmares: onPalmares,
            onReports: onReports,
            onChanged: () {
              context.read<ResultsDashboardCubit>().retry();
              context.read<ResultsFillingCubit>().refresh();
            },
          ),
        const SizedBox(height: AppSpacing.lg),
        ResultsClosingPalmares(
          academicYearId: academicYearId,
          dashboard: dashboard,
          onPalmares: onPalmares,
        ),
      ],
    );
  }
}
