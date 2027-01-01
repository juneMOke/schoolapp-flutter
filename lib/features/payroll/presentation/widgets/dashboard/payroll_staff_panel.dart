import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/keyboard/search_shortcuts.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_pager.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_staff_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ce que chaque salarié perçoit » : filtre et recherche partent au serveur,
/// qui rend les lignes et leur total ; le PDF part sur les mêmes paramètres
/// (règle n° 14).
class PayrollStaffPanel extends StatelessWidget {
  final PayrollDashboardState state;
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;
  final ValueChanged<PayrollDashboardRow> onOpen;

  const PayrollStaffPanel({
    super.key,
    required this.state,
    required this.dashboard,
    required this.section,
    required this.onOpen,
  });

  /// Rend `true` si le document s'est ouvert.
  Future<bool> _pdf(BuildContext context) async {
    final cubit = context.read<PayrollDashboardCubit>();
    final l10n = AppLocalizations.of(context)!;
    final month = dashboard.month;
    final result = await cubit.pdf();
    if (!context.mounted) return false;
    return result.fold(
      (failure) {
        showPayrollNotice(
          context,
          PayrollNotice(switch (failure) {
            NetworkFailure() => PayrollNoticeKind.offline,
            TooManyRequestsFailure() => PayrollNoticeKind.renderBusy,
            _ => PayrollNoticeKind.downloadFailed,
          }),
          monthLabel: PayrollLabels.month(context, month),
        );
        return false;
      },
      (bytes) {
        unawaited(
          showEteeloDocumentViewer(
            context,
            title: l10n.payrollDashStaffTitle,
            document: PrintableDocument(
              bytes: bytes,
              fileName: '${l10n.payrollDashPdfFileName(month)}.pdf',
            ),
          ),
        );
        return true;
      },
    );
  }

  @override
  Widget build(BuildContext context) => SearchFocusShortcut(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(context),
        const SizedBox(height: AppSpacing.md),
        if (section.rows.isEmpty)
          _empty(context)
        else
          AnimatedOpacity(
            // Une relecture en vol grise la liste sans la retirer.
            opacity: state.refreshing ? AppDimensions.payrollTbFaded : 1,
            duration: Duration.zero,
            child: PayrollDashPager(
              total: section.rows.length,
              question: (
                dashboard.month,
                section.currency,
                state.filter,
                state.askedSearch,
              ),
              builder: (from, to) => PayrollStaffTable(
                key: ValueKey((dashboard.month, state.filter, from)),
                section: section,
                rows: section.rows.sublist(from, to),
                validated: dashboard.isValidated,
                onOpen: onOpen,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _head(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = PayrollWindow.isNarrow(context);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.payrollDashStaffTitle,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          [
            PayrollLabels.month(context, dashboard.month),
            l10n.payrollTbAgents(section.rows.length),
            if (dashboard.provisional) l10n.payrollTbProvisional,
          ].join(' · '),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final tools = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Avant la validation, rien n'est versé : rien à filtrer (R11).
        if (dashboard.isValidated || state.filter != PayrollDashboardFilter.all)
          _filters(context, l10n),
        SizedBox(
          width: narrow ? double.infinity : AppDimensions.payrollTbSearch,
          child: DebouncedSearchField(
            query: state.search,
            label: l10n.payrollDashSearchHint,
            hint: l10n.payrollTbSearch,
            hideLabel: true,
            clearLabel: l10n.payrollDashShowAll,
            // Le cubit attend déjà la fin de la frappe.
            delay: Duration.zero,
            onChanged: context.read<PayrollDashboardCubit>().setSearch,
          ),
        ),
        _pdfButton(context, l10n),
      ],
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [title, tools],
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [title, tools],
    );
  }

  Widget _filters(BuildContext context, AppLocalizations l10n) =>
      SegmentedTabFilter<PayrollDashboardFilter>(
        semanticsLabel: l10n.payrollDashStaffTitle,
        style: const SegmentedTabFilterStyle(
          selectedBackgroundColor: AppColors.bleuArdoise,
          minimumTapTarget: AppDimensions.minTouchTarget,
        ),
        selected: state.filter,
        onSelected: (filter) =>
            unawaited(context.read<PayrollDashboardCubit>().setFilter(filter)),
        options: [
          for (final filter in PayrollDashboardFilter.values)
            SegmentedTabOption(
              value: filter,
              label: switch (filter) {
                PayrollDashboardFilter.all => l10n.payrollFilterAll,
                PayrollDashboardFilter.outstanding =>
                  l10n.payrollDashFilterOutstanding,
                PayrollDashboardFilter.settled => l10n.payrollDashFilterSettled,
              },
            ),
        ],
      );

  Widget _pdfButton(BuildContext context, AppLocalizations l10n) {
    final button = EteeloExportStatusButton.pdf(
      label: l10n.payrollDashPdf,
      busyLabel: l10n.payrollTbPdfBusy,
      doneLabel: l10n.payrollTbPdfDone,
      plain: true,
      // Le PDF couvre toutes les devises : il s'ouvre dès qu'une a des lignes.
      onPressed:
          dashboard.fromCache ||
              dashboard.currencies.every((c) => c.rows.isEmpty)
          ? null
          : () => _pdf(context),
    );
    return dashboard.fromCache
        ? Tooltip(message: l10n.payrollTbPdfOffline, child: button)
        : button;
  }

  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.payrollDashStaffEmpty,
      description: state.hasRowFilters ? l10n.payrollTbStaffEmptyHint : null,
      medallionIcon: Icons.search_off_rounded,
      fullWidthCard: true,
      primaryAction: state.hasRowFilters
          ? EteeloButton.secondary(
              label: l10n.payrollDashShowAll,
              onPressed: () => unawaited(
                context.read<PayrollDashboardCubit>().clearRowFilters(),
              ),
              fullWidth: false,
            )
          : null,
    );
  }
}
