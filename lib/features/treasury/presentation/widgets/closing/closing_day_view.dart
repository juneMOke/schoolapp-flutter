import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/grid/eteelo_grid_view.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_blocks.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_nav_bar.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_status_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_scroll_target.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/closing_report_bar.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de l'écran, câblés par la page ; `null` quand ils ne sont pas
/// offerts (droits).
class ClosingCallbacks {
  final void Function(CashDaySummary summary)? close;
  final void Function(CashDaySummary summary)? reopen;
  final Future<void> Function(CashMovement movement, bool alreadyCounted)?
  answer;
  final VoidCallback? configure;

  /// Le rapport du jour, dans sa visionneuse.
  final void Function(TreasuryDay day)? openReport;

  const ClosingCallbacks({
    this.close,
    this.reopen,
    this.answer,
    this.configure,
    this.openReport,
  });
}

/// La journée de Clôture de caisse (B2–B5) : son état, une carte par caisse
/// et le rapport du jour.
class ClosingDayView extends StatelessWidget {
  final CashClosingState state;
  final ClosingCallbacks callbacks;
  final bool online;

  /// La caisse à amener en vue ; `null` : aucune.
  final String? targetRegister;
  final VoidCallback onTargetReached;

  const ClosingDayView({
    super.key,
    required this.onTargetReached,
    this.targetRegister,
    required this.state,
    required this.callbacks,
    required this.online,
  });

  @override
  Widget build(BuildContext context) => _body(context, state);

  Widget _body(BuildContext context, CashClosingState state) {
    final l10n = AppLocalizations.of(context)!;
    final day = state.day;
    final configure = callbacks.configure;
    return switch (state.status) {
      CashClosingStatus.loading => EteeloListSkeleton(
        rowCount: 2,
        pillCount: 2,
        showAvatar: false,
        semanticsLabel: l10n.treasuryDayLoading,
      ),
      CashClosingStatus.failure => TreasuryResultsErrorState(
        failure: state.failure ?? const ServerFailure(),
        onRetry: context.read<CashClosingCubit>().load,
      ),
      _ when day == null || day.registers.isEmpty => EteeloEmptyResult(
        label: l10n.treasuryEmptyTitle,
        description: l10n.treasuryEmptyClosing,
        medallionIcon: Icons.payments_outlined,
        fullWidthCard: true,
        primaryAction: configure == null
            ? null
            : EteeloButton.primary(
                label: l10n.treasuryConfigureRegisters,
                icon: Icons.settings_outlined,
                onPressed: configure,
                fullWidth: false,
              ),
      ),
      // La journée d'arrivée monte de 4 dp à la place de la précédente (M3).
      _ => EtRiseIn(
        key: ValueKey(day.date),
        duration: AppMotion.layout,
        offset: const Offset(0, AppSpacing.xs),
        child: _day(context, state, day),
      ),
    };
  }

  Widget _day(BuildContext context, CashClosingState state, TreasuryDay day) {
    final l10n = AppLocalizations.of(context)!;
    final close = callbacks.close;
    final blocks = closingBlocksOf(
      state,
      day,
      canClose: close != null,
      online: online,
    );
    // Une ligne arrivée après une clôture se règle sur sa propre journée,
    // même passée : le serveur compte toutes celles qui attendent jusqu'à
    // aujourd'hui, et refuserait la clôture du jour tant qu'il en reste une.
    final answer = online ? callbacks.answer : null;
    final reopen = callbacks.reopen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayStatusBanner(day: day),
        const SizedBox(height: AppSpacing.lg),
        EteeloGridView(
          itemCount: day.registers.length,
          padding: EdgeInsets.zero,
          // Deux cartes côte à côte seulement si chacune garde son registre
          // en colonnes (reçu, élève, frais) : à 340, un portable de 1 366
          // les affichait sur deux lignes, et le N° de reçu disparaissait.
          minItemWidth: DayCard.ledgerColumnsMinWidth,
          spacing: AppSpacing.lg,
          itemBuilder: (context, index) {
            final summary = day.registers[index];
            final register = summary.register;
            return TreasuryScrollTarget(
              active: register.id == targetRegister,
              onReached: onTargetReached,
              child: DayCard(
                key: ValueKey('${register.id}-${day.date}'),
                summary: summary,
                date: day.date,
                isToday: day.isToday,
                block: blocks[register.id],
                pendingSyncCount: state.pendingSync[register.currency] ?? 0,
                onClose: close == null ? null : () => close(summary),
                onReopen:
                    reopen != null && online && day.isToday && summary.isClosed
                    ? () => reopen(summary)
                    : null,
                onAnswer: answer,
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        ClosingReportBar(
          // La barre du jour voisin ne luit pas : elle n'a rien déverrouillé.
          key: ValueKey(day.date),
          label: l10n.treasuryReportOneDaily,
          title: capitalizeFirst(l10n.treasuryDayLong(day.date)),
          reportId: CashReportIds.daily(day.date),
          status: day.dayClosed
              ? ClosingReportStatus.finalReport
              : ClosingReportStatus.notClosed,
          lockedBy: day.isToday ? day.registers.length - day.closedCount : 0,
          online: online,
        ),
        if (!TreasuryWindow.isNarrow(context)) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.treasuryArrowsTip,
            textAlign: TextAlign.center,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
