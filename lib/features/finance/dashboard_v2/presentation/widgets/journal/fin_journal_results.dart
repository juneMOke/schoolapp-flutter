import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_footer.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_table.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/states/fin_dash_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La zone des résultats du journal : fantômes, erreur, vide, ou la page et
/// sa pagination. M4 : pendant une relecture, l'ancienne page reste à 35 % ;
/// la nouvelle remonte à 100 % en 300 ms.
class FinJournalResults extends StatelessWidget {
  final FinJournalState state;
  final FinJournalFilter filter;
  final Map<String, Color> feeColors;
  final FinLineFlash? flash;
  final ValueChanged<FinJournalLine> onLine;
  final ValueChanged<int> onPage;
  final ValueChanged<FinJournalFilter> onFilter;
  final VoidCallback onRetry;

  const FinJournalResults({
    super.key,
    required this.state,
    required this.filter,
    required this.onLine,
    required this.onPage,
    required this.onFilter,
    required this.onRetry,
    this.feeColors = const {},
    this.flash,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.page;
    if (state.firstLoad || (page == null && state.failure == null)) {
      return EteeloListSkeleton(
        rowCount: 10,
        semanticsLabel: l10n.finDashJournalLoading,
      );
    }
    if (page == null) {
      return FinDashResultsErrorState(
        failure: state.failure!,
        onRetry: onRetry,
      );
    }
    if (page.lines.isEmpty) {
      return EteeloEmptyResult(
        label: filter.hasCriteria
            ? l10n.finDashJournalEmpty
            : filter.status == FinJournalStatus.cancelled
            ? l10n.finDashJournalEmptyCancelled
            : l10n.finDashJournalEmptyAll,
        medallionIcon: Icons.receipt_long_outlined,
        fullWidthCard: true,
        primaryAction: filter.hasCriteria
            ? TextButton(
                onPressed: () => onFilter(filter.cleared()),
                child: Text(l10n.finDashClearFilters),
              )
            : null,
      );
    }
    final still = MediaQuery.disableAnimationsOf(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinJournalTable(
          lines: page.lines,
          onLine: onLine,
          feeColors: feeColors,
          flash: flash,
        ),
        const SizedBox(height: AppSpacing.md),
        FinJournalFooter(page: page, enabled: !state.loading, onPage: onPage),
      ],
    );
    if (state.loading) {
      return Opacity(
        opacity: AppDimensions.finDashJournalFadedOpacity,
        child: list,
      );
    }
    // Chaque nouvelle page (filtre, page, période) repart de 35 %.
    return TweenAnimationBuilder<double>(
      key: ObjectKey(page),
      tween: Tween(
        begin: still ? 1 : AppDimensions.finDashJournalFadedOpacity,
        end: 1,
      ),
      duration: still ? Duration.zero : AppMotion.selectionBar,
      curve: AppMotion.easeOut,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: list,
    );
  }
}

/// « Chaque reçu compte au jour où l'argent est perçu… » (bandeau d'aide).
class FinJournalNote extends StatelessWidget {
  final String text;

  /// Les annulations : la note rougit avec leur statut (maquette 15).
  final bool cancelled;

  const FinJournalNote({super.key, required this.text, this.cancelled = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: cancelled ? AppColors.finDashCancelSoft : AppColors.finDashUsdWash,
      borderRadius: AppRadius.brSm,
    ),
    child: Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppDimensions.detailMiniIconSize,
          color: cancelled ? AppColors.finDashCancel : AppColors.bleuArdoise,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
