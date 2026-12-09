import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Une option d'une liste à statut.
class ResultsPickerOption<T> {
  final T value;
  final String label;

  /// Une ligne secondaire (« P3 + P4 », « 91 % saisi ») ; `null` : aucune.
  final String? detail;
  final ResultsStatusLook? status;
  final bool enabled;

  /// Un titre de groupe dans la liste ouverte (un domaine du bulletin) :
  /// ni choisi ni touché.
  final bool isHeader;

  const ResultsPickerOption({
    required this.value,
    required this.label,
    this.detail,
    this.status,
    this.enabled = true,
  }) : isHeader = false;

  const ResultsPickerOption.header({required this.value, required this.label})
    : detail = null,
      status = null,
      enabled = false,
      isHeader = true;
}

/// La liste déroulante à statut : libellé, valeur, ligne secondaire (et
/// pastille de statut), flèche. Ouverte : coche sur le choix courant, ligne
/// secondaire sous chaque option, statut à droite, options « À venir »
/// grisées. Le clavier (flèches, Entrée, Échap) et le clic à côté viennent
/// du menu.
class ResultsStatusPicker<T> extends StatelessWidget {
  final String label;
  final List<ResultsPickerOption<T>> options;
  final T? value;
  final String? placeholder;
  final ValueChanged<T> onChanged;
  final bool enabled;

  /// La ligne secondaire tient sous chaque option de la liste ouverte.
  final bool detailInMenu;

  /// La coche du choix courant dans la liste ouverte.
  final Color checkColor;

  const ResultsStatusPicker({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.enabled = true,
    this.detailInMenu = false,
    this.checkColor = AppColors.bleuArdoise,
  });

  ResultsPickerOption<T>? get _selected {
    for (final option in options) {
      if (!option.isHeader && option.value == value) return option;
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
              if (option.isHeader)
                _Header(label: option.label)
              else
                MenuItemButton(
                  onPressed: option.enabled
                      ? () => onChanged(option.value)
                      : null,
                  leadingIcon: SizedBox(
                    width: AppDimensions.spacingM,
                    child: option.value == value
                        ? Icon(
                            Icons.check,
                            size: AppDimensions.spacingM,
                            color: checkColor,
                          )
                        : null,
                  ),
                  trailingIcon: option.status == null
                      ? null
                      : ResultsStatusTag(look: option.status!),
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(
                      Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
                  child: _OptionLabel(
                    option: option,
                    selected: option.value == value,
                    withDetail: detailInMenu,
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

class _Header extends StatelessWidget {
  final String label;

  const _Header({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppDimensions.spacingM,
      AppDimensions.spacingS,
      AppDimensions.spacingM,
      AppDimensions.spacingXS,
    ),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _OptionLabel<T> extends StatelessWidget {
  final ResultsPickerOption<T> option;
  final bool selected;
  final bool withDetail;

  const _OptionLabel({
    required this.option,
    required this.selected,
    required this.withDetail,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      option.label,
      style: AppTextStyles.body.copyWith(
        color: option.enabled ? AppColors.textPrimary : AppColors.textMuted,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
    final detail = option.detail;
    if (!withDetail || detail == null || detail.isEmpty) return text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          text,
          Text(
            detail,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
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
                            (option.detail != null || option.status != null))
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
                                if (option.status != null)
                                  ResultsStatusTag(look: option.status!),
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
