import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le panneau des jours, commun au Registre et à Validations : « {n} jours »,
/// tout déplier, les jours en cascade, dix par page.
class ExpenseDaysPanel extends StatelessWidget {
  /// Ce qui coiffe les jours dans le même cadre : le tri, le lot.
  final Widget? header;
  final int total;
  final String hint;
  final bool everyDayOpen;
  final VoidCallback onToggleAll;
  final int page;
  final int pageCount;
  final int daysPerPage;
  final ValueChanged<int> onPage;

  /// Les jours de la page ; [dayBuilder] sait si les colonnes tiennent.
  final List<DateTime> days;
  final Widget Function(int index, bool wide) dayBuilder;

  const ExpenseDaysPanel({
    super.key,
    this.header,
    required this.total,
    required this.hint,
    required this.everyDayOpen,
    required this.onToggleAll,
    required this.page,
    required this.pageCount,
    required this.daysPerPage,
    required this.onPage,
    required this.days,
    required this.dayBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final from = page * daysPerPage;
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= AppBreakpoints.detailCompactMax;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?header,
                _head(l10n),
                for (final (i, day) in days.indexed)
                  EtRiseIn(
                    key: ValueKey(day),
                    delay: AppMotion.groupStagger * i,
                    duration: AppMotion.slideIn,
                    offset: const Offset(0, AppDimensions.finBillRise),
                    child: dayBuilder(i, wide),
                  ),
                if (pageCount > 1)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: EteeloTableFooter(
                      range: l10n.depRegDaysRange(
                        from + 1,
                        from + days.length,
                        total,
                      ),
                      currentPage: page + 1,
                      totalPages: pageCount,
                      onPageSelected: (p) => onPage(p - 1),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    decoration: const BoxDecoration(
      color: AppColors.rtbGroupSurface,
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${l10n.depRegDays(total)}   ',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: hint),
            ],
          ),
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
        TextButton.icon(
          onPressed: onToggleAll,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
            foregroundColor: AppColors.bleuArdoise,
          ),
          icon: Icon(
            everyDayOpen
                ? Icons.unfold_less_rounded
                : Icons.unfold_more_rounded,
            size: AppDimensions.kubaBannerActionIcon,
          ),
          label: Text(
            everyDayOpen ? l10n.depRegCollapseAll : l10n.depRegExpandAll,
          ),
        ),
      ],
    ),
  );
}
