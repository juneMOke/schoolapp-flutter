import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rappel des touches (R6) : « Entrée élève suivant · ↑ ↓ naviguer · A
/// absent · D dispensé · Échap annuler · , décimale ».
class CoteCourseKeys extends StatelessWidget {
  const CoteCourseKeys({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = <(List<String>, String)>[
      ([l10n.coteCourseHelpKey], l10n.coteKeyNextStudent),
      (['↑', '↓'], l10n.coteKeyMove),
      (['A'], l10n.coteKeyAbsent),
      (['D'], l10n.coteKeyExempt),
      ([l10n.coteKeyEscape], l10n.coteKeyCancel),
      ([','], l10n.coteKeyDecimal),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (keys, label) in groups)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final key in keys) ...[
                _Key(key),
                const SizedBox(width: AppSpacing.tight),
              ],
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  final String label;

  const _Key(this.label);

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: AppDimensions.coteKeyMin),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.tight,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brSm,
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// « Case vide suivante · Tshimanga ».
class CoteNextEmptyButton extends StatelessWidget {
  final String name;
  final VoidCallback onPressed;

  const CoteNextEmptyButton({
    super.key,
    required this.name,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(
      Icons.skip_next_outlined,
      size: AppDimensions.coteInlineIconSize,
    ),
    label: Text(
      AppLocalizations.of(context)!.coteCourseNextEmptyShort(name),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    style: OutlinedButton.styleFrom(
      backgroundColor: AppColors.surfaceRaised,
      foregroundColor: AppColors.bleuProfond,
      minimumSize: Size(0, pointerTarget(context, AppDimensions.coteNextEmpty)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: const BorderSide(color: AppColors.rtbOutlineButton),
      shape: const StadiumBorder(),
      textStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
