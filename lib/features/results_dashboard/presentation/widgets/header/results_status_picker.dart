import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';

/// Une option d'une liste à statut.
class ResultsPickerOption<T> {
  final T value;
  final String label;

  /// Une ligne secondaire (« P3 + P4 ») ; `null` : aucune.
  final String? detail;
  final ResultsStatut? statut;
  final bool groupStatut;
  final bool enabled;

  const ResultsPickerOption({
    required this.value,
    required this.label,
    this.detail,
    this.statut,
    this.groupStatut = false,
    this.enabled = true,
  });
}

/// La liste déroulante à statut (spec §4.8) : libellé, valeur, ligne
/// secondaire (périodes couvertes + pastille de statut), flèche. Ouverte :
/// coche sur le choix courant, statut à droite, options « À venir » grisées.
/// Le clavier (flèches, Entrée, Échap) et le clic à côté viennent du menu.
class ResultsStatusPicker<T> extends StatelessWidget {
  final String label;
  final List<ResultsPickerOption<T>> options;
  final T? value;
  final String? placeholder;
  final ValueChanged<T> onChanged;
  final bool enabled;

  const ResultsStatusPicker({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.enabled = true,
  });

  ResultsPickerOption<T>? get _selected {
    for (final option in options) {
      if (option.value == value) return option;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final active = enabled && options.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppDimensions.spacingXS),
        MenuAnchor(
          alignmentOffset: const Offset(0, AppDimensions.spacingXS),
          style: const MenuStyle(
            backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
          ),
          menuChildren: [
            for (final option in options)
              MenuItemButton(
                onPressed: option.enabled
                    ? () => onChanged(option.value)
                    : null,
                leadingIcon: SizedBox(
                  width: AppDimensions.spacingM,
                  child: option.value == value
                      ? const Icon(
                          Icons.check,
                          size: AppDimensions.spacingM,
                          color: AppColors.bleuArdoise,
                        )
                      : null,
                ),
                trailingIcon: option.statut == null
                    ? null
                    : ResultsStatusTag(
                        statut: option.statut!,
                        group: option.groupStatut,
                      ),
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(
                    Size(0, AppDimensions.minTouchTarget),
                  ),
                ),
                child: Text(
                  option.label,
                  style: AppTextStyles.body.copyWith(
                    color: option.enabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                    fontWeight: option.value == value
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
          ],
          builder: (context, controller, _) => _Field(
            selected: selected,
            placeholder: placeholder,
            enabled: active,
            open: controller.isOpen,
            onTap: active
                ? () =>
                      controller.isOpen ? controller.close() : controller.open()
                : null,
            semanticsLabel: label,
          ),
        ),
      ],
    );
  }
}

class _Field<T> extends StatelessWidget {
  final ResultsPickerOption<T>? selected;
  final String? placeholder;
  final bool enabled;
  final bool open;
  final VoidCallback? onTap;
  final String semanticsLabel;

  const _Field({
    required this.selected,
    required this.placeholder,
    required this.enabled,
    required this.open,
    required this.onTap,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final option = selected;
    final text = option?.label ?? placeholder ?? '';
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      value: text,
      child: Material(
        color: enabled ? AppColors.surfaceRaised : AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          side: BorderSide(
            color: open ? AppColors.bleuArdoise : AppColors.rtbCellBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.rtbPickerHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
                vertical: AppDimensions.spacingS - AppDimensions.spacingXS,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: enabled && option != null
                                ? AppColors.bleuProfond
                                : AppColors.textMuted,
                          ),
                        ),
                        if (option != null &&
                            (option.detail != null || option.statut != null))
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppDimensions.spacingXS,
                            ),
                            child: Wrap(
                              spacing: AppDimensions.spacingXS,
                              runSpacing: AppDimensions.spacingXS,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (option.detail != null &&
                                    option.detail!.isNotEmpty)
                                  Text(
                                    option.detail!,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                if (option.statut != null)
                                  ResultsStatusTag(
                                    statut: option.statut!,
                                    group: option.groupStatut,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: resultsMotion(context)
                        ? kThemeAnimationDuration
                        : Duration.zero,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: enabled
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
