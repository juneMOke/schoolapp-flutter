import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/filters/expense_filter_menu.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les rubriques groupées par famille : une case par famille, une par
/// rubrique, son nombre dans la période (R4).
class ExpenseTypesMenu extends StatelessWidget {
  final List<ExpenseType> types;
  final Map<String, int> counts;
  final ExpenseRegisterFilter filter;
  final ValueChanged<ExpenseRegisterFilter> onChanged;

  const ExpenseTypesMenu({
    super.key,
    required this.types,
    required this.counts,
    required this.filter,
    required this.onChanged,
  });

  /// Les familles dans l'ordre servi ; les types sans famille en dernier.
  static List<(ExpenseFamily?, List<ExpenseType>)> grouped(
    List<ExpenseType> types,
  ) {
    final groups = <String?, (ExpenseFamily?, List<ExpenseType>)>{};
    for (final type in types) {
      (groups[type.family?.code] ??= (type.family, [])).$2.add(type);
    }
    return groups.values.toList()..sort((a, b) {
      final x = a.$1;
      final y = b.$1;
      if (x == null || y == null) {
        return x == y ? 0 : (x == null ? 1 : -1);
      }
      return x.sortOrder.compareTo(y.sortOrder);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpenseFilterMenu(
      icon: Icons.layers_outlined,
      label: l10n.depRegFilterTypes,
      active: filter.typeIds.isNotEmpty,
      badge: filter.typeIds.length,
      width: AppDimensions.depFilterMenuWideWidth,
      children: [
        for (final (family, members) in grouped(types)) ...[
          _box(
            value: _familyValue(members),
            onTap: () =>
                onChanged(filter.toggleFamily({for (final t in members) t.id})),
            child: Text(
              family?.label ?? l10n.depRegFamilyOther,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final type in members)
            _box(
              value: filter.typeIds.contains(type.id),
              onTap: () => onChanged(filter.toggleType(type.id)),
              indent: true,
              count: counts[type.id] ?? 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExpenseTypeMedallion(
                    type: type,
                    size: AppDimensions.expenseTypeTagSizeSmall,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      type.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  /// Cochée, décochée, ou partielle (`null`).
  bool? _familyValue(List<ExpenseType> members) {
    final on = members.where((t) => filter.typeIds.contains(t.id)).length;
    return on == 0 ? false : (on == members.length ? true : null);
  }

  Widget _box({
    required bool? value,
    required VoidCallback onTap,
    required Widget child,
    bool indent = false,
    int? count,
  }) => CheckboxMenuButton(
    value: value,
    tristate: true,
    closeOnActivate: false,
    onChanged: (_) => onTap(),
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(0, AppDimensions.minTouchTarget),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(
          start: indent ? AppSpacing.lg : AppSpacing.xs,
          end: AppSpacing.sm,
        ),
      ),
    ),
    trailingIcon: count == null
        ? null
        : Text(
            '$count',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
    child: child,
  );
}
