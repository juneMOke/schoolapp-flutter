import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Clôture & palmarès » (R16) : réservé à qui clôt ou rouvre.
class ResultsClosingTab extends StatelessWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;

  const ResultsClosingTab({
    super.key,
    required this.academicYearId,
    required this.dashboard,
  });

  @override
  Widget build(BuildContext context) {
    final canClose = PermissionGate.allowsAccess(context, kResultsCloseAccess);
    final canReopen = PermissionGate.allowsAccess(context, kPeriodReopenAccess);
    if (!canClose && !canReopen) {
      final l10n = AppLocalizations.of(context)!;
      return EteeloEmptyResult(
        medallionIcon: Icons.lock_outline_rounded,
        label: l10n.rdClosingReservedTitle,
        description: l10n.rdClosingReservedText,
        fullWidthCard: true,
      );
    }
    return ResultsClosureSection(
      academicYearId: academicYearId,
      dashboard: dashboard,
      canClose: canClose,
      canReopen: canReopen,
      onChanged: () {
        context.read<ResultsDashboardCubit>().retry();
        context.read<ResultsFillingCubit>().refresh();
      },
    );
  }
}
