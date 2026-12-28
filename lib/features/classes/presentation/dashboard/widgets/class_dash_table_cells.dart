import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_sort_select.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une colonne qui se trie ; la flèche dit le sens.
class ClassDashSortHeader extends StatelessWidget {
  final ClassDashSort column;
  final bool active;
  final bool ascending;
  final bool alignEnd;
  final VoidCallback onTap;

  const ClassDashSortHeader({
    super.key,
    required this.column,
    required this.active,
    required this.ascending,
    required this.onTap,
    this.alignEnd = false,
  });

  static const _restAlpha = 0.45;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = classDashColumn(column, l10n);
    return Semantics(
      button: true,
      selected: active,
      label: l10n.clsDashSortBy(label.toLowerCase()),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(context, AppDimensions.clsDashHeader),
            ),
            child: Row(
              mainAxisAlignment: alignEnd
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelCaps.copyWith(
                      color: AppColors.textOnDark,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  active && ascending
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: AppDimensions.clsDashIcon,
                  color: AppColors.textOnDark.withValues(
                    alpha: active ? 1 : _restAlpha,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Le nom de la classe derrière le trait de son cycle, code et titulaire
/// dessous.
class ClassDashNameCell extends StatelessWidget {
  final ClassDashRow row;

  const ClassDashNameCell({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = ClassDashTexts.meta(row, l10n);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
      child: Row(
        spacing: AppDimensions.clsDashRowPadV,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: ClassDashCycleStyle.of(row.family).tone,
              borderRadius: AppRadius.brPill,
            ),
            child: const SizedBox(
              width: AppDimensions.clsDashRowEdge,
              height: AppDimensions.clsDashRowEdgeHeight,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.classroom.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.finance.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.financeInk,
                  ),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// « 22 F … 12 G » au-dessus de leur barre.
class ClassDashSplitCell extends StatelessWidget {
  final ClassLoad load;

  const ClassDashSplitCell({super.key, required this.load});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.clsDashGirlsShort(load.girls),
                style: style.copyWith(color: AppColors.clsDashGirls),
              ),
              Text(
                l10n.clsDashBoysShort(load.boys),
                style: style.copyWith(color: AppColors.clsDashBoys),
              ),
            ],
          ),
          ClassDashSplitBar(load: load, height: AppDimensions.clsDashRowBar),
        ],
      ),
    );
  }
}
