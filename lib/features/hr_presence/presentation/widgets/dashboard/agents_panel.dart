import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_attendance_report_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/agents_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/hr_attendance_report_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Assiduité par agent » : la liste de la période, du moins au plus assidu,
/// cherchée sur place ; le PDF reprend la même question.
class AgentsPanel extends StatelessWidget {
  final HrPresenceDashboardState state;
  final String periodLabel;
  final ValueChanged<HrAttendanceAgent> onAgent;

  const AgentsPanel({
    super.key,
    required this.state,
    required this.periodLabel,
    required this.onAgent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceDashboardCubit>();
    final rows = state.visibleStaff;
    return ResultsPanel(
      icon: Icons.groups_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.hrPresDashAgents,
      subtitle: l10n.hrPresDashAgentsHint(periodLabel),
      action: _PdfButton(state: state),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: box.maxWidth < AppBreakpoints.dataTableCardsMax
                    ? box.maxWidth
                    : AppDimensions.hrPresDashSearchWidth,
                child: DebouncedSearchField(
                  query: state.text,
                  label: l10n.hrPresenceStaffSearchLabel,
                  hint: l10n.hrPresenceStaffSearchPlaceholder,
                  hideLabel: true,
                  onChanged: cubit.setText,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (rows.isEmpty)
            _noMatch(l10n, cubit)
          else
            DashPager(
              total: rows.length,
              question: (state.window, state.text),
              builder: (from, to) =>
                  AgentsTable(rows: rows.sublist(from, to), onAgent: onAgent),
            ),
        ],
      ),
    );
  }

  Widget _noMatch(AppLocalizations l10n, HrPresenceDashboardCubit cubit) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            Text(
              l10n.hrPresenceStaffEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.hrPresenceStaffEmptyMessage(state.text.trim()),
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            KubaButton(
              label: l10n.hrPresenceStaffShowAll,
              icon: Icons.sync_rounded,
              tone: KubaButtonTone.outline,
              onPressed: cubit.clearText,
            ),
          ],
        ),
      );
}

/// Le PDF du serveur, sur la question de l'écran. Éteint quand la tablette a
/// calculé les chiffres : la pièce en dirait d'autres.
class _PdfButton extends StatelessWidget {
  final HrPresenceDashboardState state;

  const _PdfButton({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final window = state.window;
    final tablet = state.dashboard?.source == HrPresenceSource.tablet;
    return BlocConsumer<HrAttendanceReportCubit, HrAttendanceReportState>(
      listenWhen: (_, current) => current.hasDelivery,
      listener: (context, report) => unawaited(
        HrAttendanceReportButton.deliver(
          context,
          report,
          HrAttendanceReportKind.attendance,
        ),
      ),
      buildWhen: (previous, current) => previous.isBusy != current.isBusy,
      builder: (context, report) {
        final cubit = context.read<HrAttendanceReportCubit>();
        final waiting = report.status == HrAttendanceReportStatus.cooldown;
        final button = EteeloExportStatusButton.pdf(
          plain: true,
          label: waiting ? l10n.hrStaffReportWaiting : l10n.hrRosterPdf,
          busyLabel: l10n.hrStaffReportPreparing,
          doneLabel: l10n.hrPresDashPdfDone,
          onPressed:
              tablet || waiting || window == null || state.visibleStaff.isEmpty
              ? null
              : () async {
                  final delivered = cubit.stream.firstWhere(
                    (state) => state.hasDelivery,
                    orElse: () => cubit.state,
                  );
                  await cubit.download(window, search: state.text);
                  return (await delivered).report != null;
                },
        );
        return tablet
            ? Tooltip(message: l10n.hrPresDashPdfOffline, child: button)
            : button;
      },
    );
  }
}
