import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_bits.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_table.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/states/shop_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La zone des résultats : fantômes, erreur, vide, ou la page. Pendant une
/// relecture l'ancienne page reste à 35 %, la nouvelle remonte à 100 % (M4).
class ShopJournalResults extends StatelessWidget {
  final ShopJournalState state;
  final ShopJournalFilter filter;
  final ShopRowFlash? flash;
  final ValueChanged<String> onOpen;
  final ValueChanged<int> onPage;
  final ValueChanged<ShopJournalFilter> onFilter;
  final VoidCallback onRetry;

  const ShopJournalResults({
    super.key,
    required this.state,
    required this.filter,
    required this.flash,
    required this.onOpen,
    required this.onPage,
    required this.onFilter,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.page;
    if (page == null) {
      final failure = state.failure;
      return failure == null
          ? EteeloListSkeleton(
              rowCount: 10,
              semanticsLabel: l10n.shopJournalLoading,
            )
          : ShopResultsErrorState(failure: failure, onRetry: onRetry);
    }
    if (page.rows.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.shopJournalEmpty,
        description: l10n.shopJournalEmptyHint,
        medallionIcon: Icons.receipt_long_outlined,
        fullWidthCard: true,
        primaryAction: filter.hasCriteria
            ? TextButton(
                onPressed: () => onFilter(filter.cleared()),
                child: Text(l10n.shopJournalClear),
              )
            : null,
      );
    }
    final still = MediaQuery.disableAnimationsOf(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShopJournalTable(
          rows: page.rows,
          view: page.rows.first is ShopStudentRow
              ? ShopJournalView.student
              : ShopJournalView.sale,
          flash: flash,
          onOpen: onOpen,
        ),
        const SizedBox(height: AppSpacing.md),
        _footer(l10n, page),
      ],
    );
    if (state.loading) {
      return Opacity(
        opacity: AppDimensions.finDashJournalFadedOpacity,
        child: list,
      );
    }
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

  Widget _footer(AppLocalizations l10n, ShopJournalPage page) {
    final from = page.page * page.size + 1;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        // Q15 : le nouveau compte se dit après un filtre.
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.shopJournalRange(
              formatCount(from),
              formatCount(from + page.rows.length - 1),
              formatCount(page.totalElements),
              filter.view.wire,
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (page.totalPages > 1)
          EteeloPageNumbers(
            currentPage: page.page + 1,
            totalPages: page.totalPages,
            enabled: !state.loading,
            onPageSelected: (p) => onPage(p - 1),
          ),
      ],
    );
  }
}
