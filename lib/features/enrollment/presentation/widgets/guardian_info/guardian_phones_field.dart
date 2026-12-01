import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_phone_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc « Téléphones n sur 3 » d'une carte de tuteur (R11, R12) : le numéro
/// principal (« Principal · relances et portail parent »), puis les
/// secondaires avec « Rendre principal » et « Retirer », et « Ajouter un
/// numéro » tant qu'il en reste moins de trois. Le choix du pays est ouvert.
///
/// Sans état : la carte ([ParentItem]) tient les contrôleurs et les erreurs.
class GuardianPhonesField extends StatelessWidget {
  final TextEditingController primaryController;
  final List<TextEditingController> secondaryControllers;

  /// Erreur sous chaque champ, principal en tête (`null` = aucune).
  final List<String?> errors;
  final bool readOnly;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onRemoveSecondary;
  final ValueChanged<int>? onMakePrimary;

  const GuardianPhonesField({
    super.key,
    required this.primaryController,
    required this.secondaryControllers,
    this.errors = const [],
    this.readOnly = false,
    this.onAdd,
    this.onRemoveSecondary,
    this.onMakePrimary,
  });

  String? _errorAt(int index) => index < errors.length ? errors[index] : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = 1 + secondaryControllers.length;
    final canAdd =
        !readOnly && onAdd != null && count < ParentItemValue.maxPhones;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.guardianPhonesTitle, style: AppTypography.titleSmall),
            Text(
              l10n.guardianPhonesCount(count),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _PhoneRow(
          controller: primaryController,
          label: l10n.guardianPhonePrimaryHint,
          error: _errorAt(0),
          readOnly: readOnly,
          badge: _PrimaryBadge(label: l10n.guardianPhonePrimaryBadge),
        ),
        for (var i = 0; i < secondaryControllers.length; i++) ...[
          const SizedBox(height: AppSpacing.md),
          _PhoneRow(
            key: ObjectKey(secondaryControllers[i]),
            controller: secondaryControllers[i],
            label: l10n.phoneNumberLabel,
            error: _errorAt(i + 1),
            readOnly: readOnly,
            actions: readOnly
                ? const []
                : [
                    TextButton(
                      onPressed: onMakePrimary == null
                          ? null
                          : () => onMakePrimary!(i),
                      child: Text(l10n.guardianPhoneMakePrimary),
                    ),
                    TextButton(
                      onPressed: onRemoveSecondary == null
                          ? null
                          : () => onRemoveSecondary!(i),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(l10n.guardianPhoneRemove),
                    ),
                  ],
          ),
        ],
        if (canAdd) ...[
          const SizedBox(height: AppSpacing.sm),
          _AddPhoneButton(label: l10n.guardianPhoneAdd, onPressed: onAdd!),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.guardianPhoneOneParentRule,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PhoneRow extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  final bool readOnly;
  final Widget? badge;
  final List<Widget> actions;

  const _PhoneRow({
    super.key,
    required this.controller,
    required this.label,
    required this.error,
    required this.readOnly,
    this.badge,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final input = EteeloPhoneInput(
      label: label,
      controller: controller,
      readOnly: readOnly,
      errorText: error,
      selectableCountries: PhoneCountry.selectable,
      dialCodeSemanticLabel: l10n.phoneNumberCountryCodeLabel,
    );
    final trailing = [?badge, ...actions];
    if (trailing.isEmpty) return input;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Large : à droite du champ (maquette v1) ; étroit : dessous.
        if (constraints.maxWidth >=
            AppBreakpoints.guardianPhoneActionsInlineMin) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: input),
              const SizedBox(width: AppSpacing.sm),
              ...trailing,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            input,
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: trailing,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PrimaryBadge extends StatelessWidget {
  final String label;

  const _PrimaryBadge({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    decoration: const BoxDecoration(
      color: AppColors.bleuArdoise,
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_rounded, size: 16, color: AppColors.textOnDark),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// « Ajouter un numéro » : pastille en pointillés (maquette v1).
class _AddPhoneButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _AddPhoneButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => EteeloDashedContainer(
    backgroundColor: AppColors.surface,
    borderColor: AppColors.border,
    borderRadius: AppRadius.brPill,
    padding: EdgeInsets.zero,
    child: InkWell(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 16, color: AppColors.bleuArdoise),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.bleuArdoise,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
