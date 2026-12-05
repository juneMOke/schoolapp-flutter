import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_table.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payment_rows.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_export.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_filters.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/states/fees_payments_error_state.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/exports/recovery_export_buttons.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La preuve, en dernier : les lignes d'encaissement de la fenêtre, filtrées,
/// avec leurs rubriques réglées. Son état est le sien — un 403 (droit
/// nominatif manquant) ne retire rien de ce qui est au-dessus.
class FeesPaymentsCard extends StatelessWidget {
  final List<String> currencies;
  final List<FeesFilterOption> classrooms;
  final List<FeesFilterOption> feeCodes;

  /// L'année courante, pour ouvrir la fiche de facturation d'un élève ;
  /// `null` éteint les yeux.
  final String? academicYearId;

  final void Function(FeesPayment payment)? onOpenRecord;
  final DateTime Function() now;

  const FeesPaymentsCard({
    super.key,
    required this.currencies,
    required this.classrooms,
    required this.feeCodes,
    this.academicYearId,
    this.onOpenRecord,
    this.now = DateTime.now,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FeesPaymentsCubit, FeesPaymentsState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.page != curr.page ||
          prev.filter != curr.filter ||
          prev.pageIndex != curr.pageIndex ||
          prev.failure != curr.failure,
      builder: (context, state) {
        final cubit = context.read<FeesPaymentsCubit>();
        final forbidden =
            state.status == FeesPaymentsStatus.failure &&
            FeesPaymentsErrorState.isForbidden(state.failure);
        // Pendant un chargement, la page affichée répond encore à l'ANCIENNE
        // question : ni ses totaux ni l'export ne doivent la présenter comme
        // celle des filtres visibles.
        final fresh = state.status == FeesPaymentsStatus.success;
        final page = fresh ? state.page : null;
        return EteeloStatsCard(
          title: l10n.feesPaymentsTitle,
          subtitle: _subtitle(page, l10n),
          icon: Icons.receipt_long_outlined,
          // Carte blanche, seul le médaillon teinté : le filet sépare l'en-tête
          // de la liste, comme sur chaque section de l'écran.
          tone: AppColors.bleuArdoise,
          toneSurface: false,
          actionsBeside: true,
          actions: [
            RecoveryFormatButtons(
              enabled: fresh && (page?.totalElements ?? 0) > 0,
              disabledReason: l10n.feesExportNothing,
              onSelected: (format) => openFeesPaymentsExport(
                context,
                window: state.window,
                filter: state.filter,
                format: format == RecoveryExportFormat.pdf
                    ? CashReportFormat.pdf
                    : CashReportFormat.xlsx,
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!forbidden) ...[
                FeesPaymentsFilters(
                  filter: state.filter,
                  currencies: currencies,
                  classrooms: classrooms,
                  feeCodes: feeCodes,
                  onChanged: cubit.setFilter,
                ),
                const SizedBox(height: AppDimensions.spacingM),
              ],
              _body(context, l10n, state),
              if (_hasMixed(state.page)) ...[
                const SizedBox(height: AppDimensions.spacingM),
                Text(
                  l10n.feesPaymentsMixedNote,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    FeesPaymentsState state,
  ) {
    final cubit = context.read<FeesPaymentsCubit>();
    if (state.status == FeesPaymentsStatus.failure) {
      return FeesPaymentsErrorState(
        failure: state.failure!,
        onRetry: cubit.retry,
      );
    }
    final page = state.page;
    final loading =
        state.status == FeesPaymentsStatus.loading ||
        state.status == FeesPaymentsStatus.initial;
    // Pendant un chargement, la page précédente reste à l'écran (les numéros
    // sont désarmés) ; seul le tout premier montre le squelette.
    if (page == null) {
      return const EteeloListSkeleton(
        rowCount: AppConstants.feesPaymentsPageSize,
      );
    }
    if (page.items.isEmpty) {
      if (loading) {
        return const EteeloListSkeleton(
          rowCount: AppConstants.feesPaymentsPageSize,
        );
      }
      final filtered = !state.filter.isEmpty;
      return EteeloEmptyResult(
        label: filtered
            ? l10n.feesPaymentsEmptyFiltered
            : l10n.feesPaymentsEmpty,
        primaryAction: filtered
            ? EteeloButton.secondary(
                label: l10n.feesFiltersReset,
                fullWidth: false,
                onPressed: () => cubit.setFilter(FeesPaymentsFilter.none),
              )
            : null,
      );
    }
    final from = state.pageIndex * cubit.pageSize + 1;
    final to = from + page.items.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FeesPaymentsTable(
          payments: page.items,
          now: now(),
          onOpen: (payment) =>
              onOpenRecord != null &&
                  feesRecordIntent(payment, academicYearId) != null
              ? () => onOpenRecord!(payment)
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloTableFooter(
          range: l10n.feesPaymentsRange(from, to, page.totalElements),
          currentPage: state.pageIndex + 1,
          totalPages: page.totalPages,
          enabled: !loading,
          onPageSelected: (p) => cubit.goToPage(p - 1),
        ),
      ],
    );
  }

  /// « 41 lignes · 4 281 $ · 8 732 500 FC » — les totaux de toute la
  /// sélection filtrée, une devise après l'autre, jamais additionnées.
  static String? _subtitle(FeesPaymentsPage? page, AppLocalizations l10n) {
    if (page == null) return null;
    final totals = FeesLabels.inCurrencyOrder(page.totals, (t) => t.currency);
    return [
      l10n.feesPaymentsLines(page.totalElements),
      for (final t in totals) FeesLabels.money(t.amount, t.currency),
      if (page.withoutReceiptNumber > 0)
        l10n.feesPaymentsUnsealed(page.withoutReceiptNumber),
    ].join(' · ');
  }

  static bool _hasMixed(FeesPaymentsPage? page) {
    final seen = <String>{};
    for (final p in page?.items ?? const <FeesPayment>[]) {
      if (!seen.add(p.paymentId)) return true;
    }
    return false;
  }
}
