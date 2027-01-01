import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un statut d'une liste ; [alarm] teinte son compteur en rouge.
typedef StatusChipOption<T> = ({
  T value,
  String label,
  IconData? icon,
  bool alarm,
});

/// Des statuts exclusifs avec leurs compteurs, au-dessus d'une liste
/// (journal de caisse, journal des ventes).
class StatusChips<T> extends StatelessWidget {
  final List<StatusChipOption<T>> options;
  final T selected;
  final Map<T, int> counts;
  final ValueChanged<T> onSelected;
  final String semanticsLabel;

  /// Le plein d'un statut choisi ; bleu ardoise par défaut.
  final Map<T, Color> fills;

  const StatusChips({
    super.key,
    required this.options,
    required this.selected,
    required this.counts,
    required this.onSelected,
    required this.semanticsLabel,
    this.fills = const {},
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticsLabel,
    child: Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final o in options)
          _Chip(
            label: o.label,
            icon: o.icon,
            count: counts[o.value],
            selected: o.value == selected,
            alarm: o.alarm,
            fill: fills[o.value] ?? AppColors.bleuArdoise,
            onTap: () => onSelected(o.value),
          ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final int? count;
  final bool selected;
  final bool alarm;
  final Color fill;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.alarm,
    required this.fill,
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
        color: selected ? fill : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brPill,
          side: BorderSide(color: selected ? fill : AppColors.border),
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
                  // Plus large que l'écran (téléphone, grand texte) : il se
                  // replie au lieu de déborder.
                  Flexible(
                    child: Text(
                      label,
                      style: AppTypography.calendarRowTitleSmall.copyWith(
                        color: ink,
                      ),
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
