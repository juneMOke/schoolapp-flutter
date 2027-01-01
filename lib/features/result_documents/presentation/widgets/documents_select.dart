import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une liste blanche à une ligne (cycle, niveau, classe, élève, filtre).
class DocumentsSelect<V> extends StatelessWidget {
  final String label;
  final String placeholder;
  final V value;
  final List<(V value, String label)> items;
  final ValueChanged<V> onChanged;

  const DocumentsSelect({
    super.key,
    required this.label,
    required this.placeholder,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = items.where((i) => i.$1 == value).firstOrNull?.$2;
    final enabled = items.isNotEmpty;
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.rdFilterRadius),
    );
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColors.surfaceRaised),
        maximumSize: WidgetStatePropertyAll(
          Size(double.infinity, MediaQuery.sizeOf(context).height / 2),
        ),
      ),
      menuChildren: [
        for (final (v, text) in items)
          MenuItemButton(
            onPressed: () => onChanged(v),
            trailingIcon: v == value
                ? const Icon(
                    Icons.check_rounded,
                    size: AppSpacing.lg,
                    color: AppColors.terreCuite,
                  )
                : null,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(
                  AppDimensions.docSelectCycle,
                  AppDimensions.minTouchTarget,
                ),
              ),
            ),
            child: Text(text),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        button: true,
        enabled: enabled,
        label: label,
        value: current ?? placeholder,
        excludeSemantics: true,
        onTap: enabled ? menu.open : null,
        child: Material(
          color: AppColors.surfaceRaised,
          shape: const RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: AppColors.rdSelectBorder),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: enabled
                ? () => menu.isOpen ? menu.close() : menu.open()
                : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: pointerTarget(context, AppDimensions.rdFilterHeight),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        current ?? placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: current == null
                              ? AppColors.textSecondary
                              : AppColors.bleuProfond,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.expand_more_rounded,
                      size: AppDimensions.rdTabIcon,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
