import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_choice_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_choice_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une liste de l'école : les choix actifs, qu'on renomme ou retire, puis les
/// retirés, qu'on peut remettre.
class PayrollConfigChoices extends StatelessWidget {
  final String title;
  final String addLabel;
  final bool modified;
  final bool readOnly;
  final List<PayrollChoice> choices;

  /// La liste en vigueur : un choix qui y est s'archive au lieu de partir.
  final List<PayrollChoice> saved;
  final ValueChanged<List<PayrollChoice>> onChanged;

  const PayrollConfigChoices({
    super.key,
    required this.title,
    required this.addLabel,
    required this.modified,
    required this.readOnly,
    required this.choices,
    required this.saved,
    required this.onChanged,
  });

  Future<void> _edit(BuildContext context, [PayrollChoice? choice]) async {
    final label = await PayrollChoicePopin.show(
      context,
      PayrollChoicePopin(
        overtitle: title,
        title: choice == null ? addLabel : choice.label,
        choices: choices,
        renaming: choice,
      ),
    );
    if (label == null) return;
    onChanged(
      choice == null
          ? PayrollChoiceList.add(choices, label)
          : PayrollChoiceList.rename(choices, choice.code, label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = PayrollChoiceList.active(choices);
    final retired = [
      for (final choice in choices)
        if (choice.archived) choice,
    ];
    final full = active.length >= PayrollPaymentSettings.maxActiveChoices;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        PayrollConfigLabel(title, modified: modified),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final choice in active)
              _ChoiceChip(
                label: choice.label,
                editLabel: l10n.payrollCfgChoiceEdit(choice.label),
                onEdit: readOnly
                    ? null
                    : () => unawaited(_edit(context, choice)),
                actionLabel: l10n.payrollCfgChoiceRemove(choice.label),
                actionIcon: Icons.close_rounded,
                onAction: readOnly || active.length <= 1
                    ? null
                    : () => onChanged(
                        PayrollChoiceList.remove(
                          choices,
                          choice.code,
                          saved: saved,
                        ),
                      ),
              ),
            if (!readOnly)
              TextButton.icon(
                onPressed: full ? null : () => unawaited(_edit(context)),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  foregroundColor: AppColors.bleuArdoise,
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(addLabel),
              ),
          ],
        ),
        if (!readOnly)
          PayrollConfigHint(
            l10n.payrollCfgChoiceLimits(
              PayrollPaymentSettings.maxActiveChoices,
            ),
          ),
        if (!readOnly && retired.isNotEmpty) ...[
          PayrollConfigHint(l10n.payrollCfgChoiceRetired),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final choice in retired)
                _ChoiceChip(
                  label: choice.label,
                  muted: true,
                  actionLabel: l10n.payrollCfgChoiceRestore(choice.label),
                  actionIcon: Icons.undo_rounded,
                  onAction: full
                      ? null
                      : () => onChanged(
                          PayrollChoiceList.restore(choices, choice.code),
                        ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Un choix : l'appui le renomme, le bouton du bout le retire ou le remet.
class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool muted;
  final String? editLabel;
  final VoidCallback? onEdit;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  const _ChoiceChip({
    required this.label,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    this.muted = false,
    this.editLabel,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: muted ? AppColors.surfaceAlt : AppColors.surfaceRaised,
    shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
    clipBehavior: Clip.antiAlias,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Semantics(
            button: onEdit != null,
            label: onEdit == null ? null : editLabel,
            excludeSemantics: onEdit != null,
            child: InkWell(
              onTap: onEdit,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSpacing.lg,
                    end: onAction == null ? AppSpacing.lg : AppSpacing.xs,
                  ),
                  child: Align(
                    widthFactor: 1,
                    child: Text(
                      label,
                      style: AppTypography.labelLarge.copyWith(
                        color: muted
                            ? AppColors.textSecondary
                            : AppColors.financeInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onAction != null)
          IconButton(
            onPressed: onAction,
            tooltip: actionLabel,
            iconSize: AppSpacing.lg,
            color: AppColors.textSecondary,
            constraints: const BoxConstraints.tightFor(
              width: AppDimensions.minTouchTarget,
              height: AppDimensions.minTouchTarget,
            ),
            icon: Icon(actionIcon),
          ),
      ],
    ),
  );
}
