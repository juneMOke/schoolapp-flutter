import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

final _controlRadius = BorderRadius.circular(
  AppDimensions.resultsBannerControlRadius,
);

TextStyle _controlText(Color ink) =>
    AppTypography.resultsBannerControl.copyWith(color: ink);

/// Le bouton à contour clair du bandeau (« Fiche centralisatrice »).
class ResultsBannerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// L'icône suit le libellé (« Tableau de bord → »).
  final bool iconAtEnd;

  const ResultsBannerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconAtEnd = false,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.detailMiniIconSize),
    iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.kubaBannerOn,
      disabledForegroundColor: AppColors.kubaBannerOnFaint,
      minimumSize: Size(
        0,
        pointerTarget(context, AppDimensions.resultsBannerButton),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: const BorderSide(color: AppColors.kubaBannerOnFaint),
      shape: const StadiumBorder(),
      textStyle: _controlText(AppColors.kubaBannerOn),
    ),
  );
}

/// Une liste déroulante sombre du bandeau (Cycle, Niveau).
class ResultsBannerSelect<T> extends StatelessWidget {
  final String semanticsLabel;
  final String placeholder;
  final List<({T value, String label})> options;
  final T? value;
  final ValueChanged<T> onChanged;

  const ResultsBannerSelect({
    super.key,
    required this.semanticsLabel,
    required this.placeholder,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.value == value).firstOrNull;
    final enabled = options.isNotEmpty;
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
      ),
      menuChildren: [
        for (final option in options)
          MenuItemButton(
            onPressed: () => onChanged(option.value),
            leadingIcon: SizedBox(
              width: AppSpacing.md,
              child: option.value == value
                  ? const Icon(
                      Icons.check_rounded,
                      size: AppSpacing.md,
                      color: AppColors.terreCuite,
                    )
                  : null,
            ),
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(0, AppDimensions.minTouchTarget),
              ),
            ),
            child: Text(option.label),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        button: true,
        enabled: enabled,
        label: semanticsLabel,
        value: current?.label,
        excludeSemantics: true,
        onTap: enabled ? menu.open : null,
        child: Material(
          color: AppColors.resultsBannerField,
          shape: RoundedRectangleBorder(
            borderRadius: _controlRadius,
            side: const BorderSide(color: AppColors.resultsBannerLine),
          ),
          child: InkWell(
            borderRadius: _controlRadius,
            onTap: enabled
                ? () => menu.isOpen ? menu.close() : menu.open()
                : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: pointerTarget(
                  context,
                  AppDimensions.resultsBannerControl,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        current?.label ?? placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _controlText(
                          current == null
                              ? AppColors.kubaBannerOnMuted
                              : AppColors.kubaBannerOn,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(
                      Icons.expand_more_rounded,
                      size: AppDimensions.detailMiniIconSize,
                      color: AppColors.kubaBannerOnMuted,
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

/// Une pastille de classe du bandeau : or une fois choisie. [detail] : ce
/// qu'une page ajoute (une moyenne) ; [badge] : une petite icône d'état.
class ResultsBannerChip extends StatelessWidget {
  final String label;
  final String? detail;
  final IconData? badge;

  /// Une icône avant le libellé (l'état d'une classe au palmarès).
  final IconData? leading;

  /// Ce que [leading] veut dire, pour le lecteur d'écran.
  final String? leadingLabel;
  final bool selected;
  final VoidCallback onTap;

  const ResultsBannerChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.badge,
    this.leading,
    this.leadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.bleuProfond : AppColors.kubaBannerOn;
    final muted = selected
        ? AppColors.bleuProfond
        : AppColors.kubaBannerOnMuted;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.orDoux : AppColors.kubaBannerTile,
        shape: RoundedRectangleBorder(
          borderRadius: _controlRadius,
          side: BorderSide(
            color: selected ? AppColors.orDoux : AppColors.resultsBannerLine,
          ),
        ),
        child: InkWell(
          borderRadius: _controlRadius,
          hoverColor: AppColors.kubaBannerTile,
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(
                context,
                AppDimensions.resultsBannerControl,
              ),
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    Icon(
                      leading,
                      size: AppDimensions.rdStateIcon,
                      color: ink,
                      semanticLabel: leadingLabel,
                    ),
                    const SizedBox(width: AppSpacing.tight),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _controlText(ink),
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      detail!,
                      style: AppTypography.labelMedium.copyWith(color: muted),
                    ),
                  ],
                  if (badge != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      badge,
                      size: AppDimensions.resultsFriseIcon,
                      color: muted,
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

/// « 7e A · 7ème (CTEB) · Changer » : au téléphone, le choix de classe se
/// replie sur une ligne.
class ResultsBannerScopeToggle extends StatelessWidget {
  final String label;
  final String action;
  final bool open;
  final VoidCallback onTap;

  const ResultsBannerScopeToggle({
    super.key,
    required this.label,
    required this.action,
    required this.open,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    child: Material(
      color: AppColors.resultsBannerField,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.resultsBannerLine),
      ),
      child: InkWell(
        borderRadius: AppRadius.brLg,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const Icon(
                  Icons.group_outlined,
                  size: AppDimensions.detailMiniIconSize,
                  color: AppColors.orDoux,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _controlText(AppColors.kubaBannerOn),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  action,
                  style: AppTypography.resultsBannerText.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: AppDimensions.detailMiniIconSize,
                  color: AppColors.kubaBannerOnMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
