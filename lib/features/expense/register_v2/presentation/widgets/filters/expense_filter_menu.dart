import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un bouton de filtre et son panneau. Le panneau défile et se retourne au
/// lieu d'être coupé par le bas de l'écran (écart Q8 de la spec).
class ExpenseFilterMenu extends StatefulWidget {
  final IconData icon;
  final String label;

  /// Le point de couleur du choix posé, à la place de l'icône.
  final Color? dot;
  final bool active;

  /// Combien de choix sont posés ; `null` ou 0 : pas de badge.
  final int? badge;
  final double width;
  final List<Widget> children;

  const ExpenseFilterMenu({
    super.key,
    required this.icon,
    required this.label,
    required this.children,
    this.dot,
    this.active = false,
    this.badge,
    this.width = AppDimensions.depFilterMenuWidth,
  });

  @override
  State<ExpenseFilterMenu> createState() => _ExpenseFilterMenuState();
}

class _ExpenseFilterMenuState extends State<ExpenseFilterMenu> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final badge = widget.badge ?? 0;
    return MenuAnchor(
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      alignmentOffset: const Offset(0, AppSpacing.sm),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColors.surfaceRaised),
        maximumSize: WidgetStatePropertyAll(
          Size(widget.width, AppDimensions.depFilterMenuMaxHeight),
        ),
        minimumSize: WidgetStatePropertyAll(Size(widget.width, 0)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(AppSpacing.sm)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        ),
      ),
      menuChildren: widget.children,
      builder: (context, controller, _) => OutlinedButton(
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.depFilterHeight),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          backgroundColor: widget.active || _open
              ? AppColors.depFilterOn
              : AppColors.surfaceRaised,
          foregroundColor: AppColors.bleuProfond,
          side: BorderSide(
            color: widget.active || _open
                ? AppColors.bleuArdoise
                : AppColors.borderStrong,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          textStyle: AppTypography.depAction.copyWith(
            fontSize: AppTypography.resultsBannerControl.fontSize,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.dot case final dot?)
              ExpenseStatusDot(color: dot)
            else
              Icon(widget.icon, size: AppDimensions.detailMiniIconSize),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(widget.label, overflow: TextOverflow.ellipsis),
            ),
            if (badge > 0) ...[
              const SizedBox(width: AppSpacing.tight),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.bleuArdoise,
                  borderRadius: AppRadius.brPill,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.tight,
                  ),
                  child: Text(
                    '$badge',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.xs),
            AnimatedRotation(
              turns: _open ? 0.5 : 0,
              duration: still ? Duration.zero : AppMotion.standard,
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le point de couleur d'un statut ; creux pour « tous ».
class ExpenseStatusDot extends StatelessWidget {
  final Color? color;

  const ExpenseStatusDot({super.key, this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.depStatusDot,
    height: AppDimensions.depStatusDot,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: color == null ? Border.all(color: AppColors.borderStrong) : null,
    ),
  );
}

/// Une option à choix unique : point, libellé, nombre, coche.
class ExpenseFilterOption extends StatelessWidget {
  final String label;
  final Color? dot;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const ExpenseFilterOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dot,
    this.count,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: MenuItemButton(
      onPressed: onTap,
      style: MenuItemButton.styleFrom(
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        backgroundColor: selected ? AppColors.depFilterOn : null,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
      ),
      leadingIcon: ExpenseStatusDot(color: dot),
      trailingIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count case final count?)
            Text(
              '$count',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          SizedBox(
            width: AppSpacing.xl,
            child: selected
                ? const Icon(
                    Icons.check_rounded,
                    size: AppDimensions.kubaBannerActionIcon,
                    color: AppColors.bleuArdoise,
                  )
                : null,
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.financeInk,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
  );
}
