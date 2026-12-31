import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_draft.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que lisent toutes les rubriques : la saisie, et si elle est ouverte.
typedef PayrollConfigForm = ({PayrollConfigDraft draft, bool readOnly});

/// « modifié », en or.
class PayrollConfigModified extends StatelessWidget {
  final String? label;

  const PayrollConfigModified({super.key, this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: const BoxDecoration(
      color: AppColors.gestureWarnSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      label ?? AppLocalizations.of(context)!.payrollCfgModified,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.presenceMarkLateInk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Le nom d'un réglage, et « modifié » à sa suite.
class PayrollConfigLabel extends StatelessWidget {
  final String text;
  final bool modified;

  const PayrollConfigLabel(this.text, {super.key, this.modified = false});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        text,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      if (modified) const PayrollConfigModified(),
    ],
  );
}

/// Une aide sous un réglage.
class PayrollConfigHint extends StatelessWidget {
  final String text;

  const PayrollConfigHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
  );
}

/// Le cadre d'un champ du barème ou de la simulation : son bord, et son unité
/// toujours lisible au bout.
InputDecoration payrollConfigDecoration({
  Color edge = AppColors.border,
  Color focus = AppColors.focusRing,
  String? unit,
  bool readOnly = false,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.brLg,
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    filled: true,
    fillColor: readOnly ? AppColors.surfaceAlt : AppColors.surfaceRaised,
    contentPadding: const EdgeInsets.all(AppSpacing.md),
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    border: border(edge),
    enabledBorder: border(edge),
    disabledBorder: border(edge),
    focusedBorder: border(focus, 2),
    suffixIconConstraints: const BoxConstraints(
      maxWidth: AppDimensions.payrollCfgSuffixMax,
    ),
    suffixIcon: unit == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.sm,
              end: AppSpacing.md,
            ),
            child: Text(
              unit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
  );
}

/// Un champ du barème : son nom, sa valeur, son unité, puis l'aide — ou ce qui
/// ne va pas. Bordé d'or quand il est modifié, grisé en lecture seule.
class PayrollConfigInput extends StatelessWidget {
  final PayrollConfigForm form;

  /// La clé du champ dans la saisie.
  final String field;
  final String label;
  final String? unit;
  final String? hint;

  const PayrollConfigInput({
    super.key,
    required this.form,
    required this.field,
    required this.label,
    this.unit,
    this.hint,
  });

  bool get _isNumber => unit != null;

  String? _error(AppLocalizations l10n) {
    if (!form.draft.isInvalid(field)) return null;
    if (!_isNumber) {
      return l10n.payrollCfgErrorTooLong(form.draft.maxLengthOf(field));
    }
    final number = form.draft.number(field);
    return l10n.payrollCfgErrorRange(
      label,
      number.format(number.min),
      number.format(number.max),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = _error(l10n);
    final modified = form.draft.isTouched(field);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        ExcludeSemantics(child: PayrollConfigLabel(label, modified: modified)),
        Semantics(
          label: label,
          child: TextField(
            controller: form.draft.controller(field),
            enabled: !form.readOnly,
            keyboardType: _isNumber
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            textInputAction: TextInputAction.next,
            style: AppTypography.finance.copyWith(
              color: form.readOnly
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              fontWeight: _isNumber ? FontWeight.w700 : FontWeight.w500,
            ),
            decoration: payrollConfigDecoration(
              edge: error != null
                  ? AppColors.error
                  : modified
                  ? AppColors.orDoux
                  : AppColors.border,
              focus: error != null ? AppColors.error : AppColors.focusRing,
              unit: unit,
              readOnly: form.readOnly,
            ),
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          )
        else if (hint case final text?)
          PayrollConfigHint(text),
      ],
    );
  }
}

/// Un réglage oui / non : toute la ligne bascule.
class PayrollConfigSwitch extends StatelessWidget {
  final PayrollConfigForm form;

  /// Le nom du réglage sur le fil : il donne son libellé.
  final String field;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  const PayrollConfigSwitch({
    super.key,
    required this.form,
    required this.field,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: form.readOnly ? null : () => onChanged(!value),
      borderRadius: AppRadius.brMd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs / 2,
                children: [
                  PayrollConfigLabel(
                    PayrollConfigTexts.field(
                      AppLocalizations.of(context)!,
                      field,
                    ),
                    modified: form.draft.touched.contains(field),
                  ),
                  PayrollConfigHint(hint),
                ],
              ),
            ),
            Switch(
              value: value,
              activeTrackColor: AppColors.gestureOk,
              inactiveThumbColor: AppColors.surfaceRaised,
              inactiveTrackColor: AppColors.textMuted,
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              onChanged: form.readOnly ? null : onChanged,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Les champs d'une rubrique, deux par ligne dès que la place le permet.
class PayrollConfigFields extends StatelessWidget {
  final List<Widget> children;

  const PayrollConfigFields({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final pair =
          children.length > 1 &&
          box.maxWidth >= AppDimensions.payrollCfgFieldPairMin;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (!pair)
            ...children
          else
            for (var i = 0; i < children.length; i += 2)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: children[i]),
                  Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
        ],
      );
    },
  );
}
