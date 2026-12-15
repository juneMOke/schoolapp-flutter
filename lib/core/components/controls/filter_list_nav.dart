import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

part 'filter_list_nav_rows.dart';

/// Une sous-ligne d'une liste active (un motif et son nombre).
class FilterListNavSub<S> {
  final S value;
  final String label;
  final int count;

  const FilterListNavSub({
    required this.value,
    required this.label,
    required this.count,
  });
}

/// Une ligne de [FilterListNav] : pastille d'icône teintée, libellé,
/// compteur ; ses sous-lignes se déroulent quand elle est active.
class FilterListNavItem<T, S> {
  final T value;
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String label;
  final int? count;
  final List<FilterListNavSub<S>> subs;

  const FilterListNavItem({
    required this.value,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.label,
    required this.count,
    this.subs = const [],
  });
}

/// Une liste verticale de filtres avec compteurs (Première inscription v2,
/// bloc C) : la ligne active a un fond teinté, un liseré et une pastille
/// pleine. Un compteur `null` est en attente (chargement).
class FilterListNav<T, S> extends StatelessWidget {
  final String title;
  final List<FilterListNavItem<T, S>> items;
  final T selected;
  final S? selectedSub;
  final ValueChanged<T> onSelected;

  /// Choisir un motif ; le rechoisir le retire (`null`).
  final ValueChanged<S?> onSubSelected;
  final String? footer;

  const FilterListNav({
    super.key,
    required this.title,
    required this.items,
    required this.selected,
    required this.onSelected,
    required this.onSubSelected,
    this.selectedSub,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.spacingM,
              bottom: AppDimensions.spacingS,
            ),
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.tableHeader.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          for (final item in items) ...[
            _NavRow<T, S>(
              item: item,
              active: item.value == selected,
              onTap: () => onSelected(item.value),
            ),
            if (item.value == selected && item.subs.isNotEmpty)
              for (final sub in item.subs)
                _SubRow<S>(
                  sub: sub,
                  tone: item.tone,
                  active: sub.value == selectedSub,
                  onTap: () => onSubSelected(
                    sub.value == selectedSub ? null : sub.value,
                  ),
                ),
          ],
          if (footer != null) ...[
            const Divider(
              height: AppDimensions.spacingL,
              indent: AppDimensions.spacingM,
              endIndent: AppDimensions.spacingM,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingM,
              ),
              child: Text(footer!, style: AppTextStyles.caption),
            ),
          ],
        ],
      ),
    );
  }
}
