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
    return Container(
      decoration: ResultsPanel.decoration(),
      // Le bord passe par-dessus les bandes de couleur des jours.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= AppBreakpoints.detailCompactMax;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?header,
                _days(l10n, box.maxWidth < AppDimensions.depHeroBeside, [
                  for (final (i, day) in days.indexed)
                    EtRiseIn(
                      key: ValueKey(day),
                      delay: AppMotion.groupStagger * i,
                      duration: AppMotion.slideIn,
                      offset: const Offset(0, AppDimensions.finBillRise),
                      child: dayBuilder(i, wide),
                    ),
                ]),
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

  /// « Tout déplier » se dessine dans la bande de titre (37) mais se touche
  /// sur 48 : il est posé par-dessus, et déborde un peu sur le premier jour.
  Widget _days(AppLocalizations l10n, bool stacked, List<Widget> days) {
    final band = stacked
        ? AppDimensions.depDaysHeadStacked
        : AppDimensions.depDaysHead;
    return Builder(
      builder: (context) {
        final height = MediaQuery.textScalerOf(context).scale(band);
        final line = MediaQuery.textScalerOf(
          context,
        ).scale(AppDimensions.depDaysHead);
        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_head(l10n, height, stacked), ...days],
            ),
            PositionedDirectional(
              end: AppSpacing.sm,
              top:
                  height -
                  line / 2 -
                  AppDimensions.minTouchTarget / 2 -
                  (stacked ? 0 : 1),
              child: _toggle(l10n),
            ),
          ],
        );
      },
    );
  }

  Widget _toggle(AppLocalizations l10n) => TextButton.icon(
    onPressed: onToggleAll,
    style: TextButton.styleFrom(
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      foregroundColor: AppColors.bleuArdoise,
      textStyle: AppTypography.depControl.copyWith(fontWeight: FontWeight.w700),
    ),
    icon: Icon(
      everyDayOpen ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
      size: AppDimensions.depTileIcon,
    ),
    label: Text(everyDayOpen ? l10n.depRegCollapseAll : l10n.depRegExpandAll),
  );

  Widget _head(AppLocalizations l10n, double height, bool stacked) => Container(
    height: height,
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      stacked ? AppSpacing.sm + 2 : 0,
      AppSpacing.lg,
      0,
    ),
    alignment: stacked
        ? AlignmentDirectional.topStart
        : AlignmentDirectional.centerStart,
    decoration: const BoxDecoration(
      color: AppColors.rtbGroupSurface,
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${l10n.depRegDays(total)}   ',
            style: AppTypography.resultsBannerControl.copyWith(
              color: AppColors.financeInk,
            ),
          ),
          TextSpan(text: hint),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    ),
  );
}
