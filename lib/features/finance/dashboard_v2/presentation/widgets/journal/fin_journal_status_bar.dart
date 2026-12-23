import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les statuts du journal avec leurs compteurs (R9) ; « Sans motif » n'existe
/// que s'il en compte (ou s'il est choisi).
class FinJournalStatusBar extends StatelessWidget {
  final FinJournalStatus selected;
  final Map<FinJournalStatus, int> counts;
  final ValueChanged<FinJournalStatus> onSelected;

  const FinJournalStatusBar({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noReason = counts[FinJournalStatus.noReason] ?? 0;
    final options = [
      (FinJournalStatus.all, l10n.finDashStatusAll, null),
      (FinJournalStatus.valid, l10n.finDashStatusValid, null),
      (
        FinJournalStatus.cancelled,
        l10n.finDashStatusCancelled,
        Icons.cancel_outlined,
      ),
      if (noReason > 0 || selected == FinJournalStatus.noReason)
        (
          FinJournalStatus.noReason,
          l10n.finDashStatusNoReason,
          Icons.warning_amber_rounded,
        ),
    ];
    return Semantics(
      container: true,
      label: l10n.finDashStatusA11y,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final (status, label, icon) in options)
            _Chip(
              label: label,
              icon: icon,
              count: counts[status],
              selected: status == selected,
              alarm:
                  status != FinJournalStatus.all &&
                  status != FinJournalStatus.valid,
              onTap: () => onSelected(status),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final int? count;
  final bool selected;
  final bool alarm;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.alarm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.blancCasse : AppColors.financeInk;
    final n = count;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: n == null ? label : '$label, ${formatCount(n)}',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.bleuArdoise : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brPill,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final i?) ...[
                    Icon(i, size: AppDimensions.detailMiniIconSize, color: ink),
                    const SizedBox(width: AppSpacing.tight),
                  ],
                  Text(
                    label,
                    style: AppTypography.calendarRowTitleSmall.copyWith(
                      color: ink,
                    ),
                  ),
                  if (n != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.kubaBannerTile
                            : alarm
                            ? AppColors.finDashCancelSoft
                            : AppColors.surfaceAlt,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.tight,
                          vertical: AppSpacing.xs / 2,
                        ),
                        child: Text(
                          formatCount(n),
                          style: AppTypography.labelSmall.copyWith(
                            color: selected
                                ? AppColors.blancCasse
                                : alarm
                                ? AppColors.finDashCancel
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
