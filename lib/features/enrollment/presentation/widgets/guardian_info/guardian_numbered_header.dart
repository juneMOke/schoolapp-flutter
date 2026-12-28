import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/relationship_label.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'un tuteur dans l'assistant (maquette v2.2) : son rang — coche
/// verte une fois la carte complète —, son nom ou « Tuteur 1 », ce qu'il est
/// pour l'élève et son numéro. Toute la ligne ouvre et ferme la carte.
class GuardianNumberedHeader extends StatelessWidget {
  final int number;

  /// La saisie en cours : le nom et le numéro suivent la frappe (maquette).
  final ParentItemValue value;
  final bool isPrimary;
  final bool isEmergencyContact;
  final bool isExpanded;
  final bool isComplete;
  final VoidCallback? onToggle;
  final VoidCallback? onRemove;

  const GuardianNumberedHeader({
    super.key,
    required this.number,
    required this.value,
    required this.isPrimary,
    required this.isEmergencyContact,
    required this.isExpanded,
    required this.isComplete,
    this.onToggle,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Ordre de l'app : NOM POST-NOM PRÉNOM.
    final name = [
      value.lastName,
      value.surname,
      value.firstName,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');
    final phone = value.phoneNumber.trim();
    final done = isComplete && name.isNotEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: isExpanded
            ? const BorderRadius.vertical(top: AppRadius.md)
            : AppRadius.brMd,
        gradient: LinearGradient(
          colors: [
            AppColors.bleuArdoise.withValues(alpha: 0.06),
            AppColors.terreCuite.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    _rank(done),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                name.isEmpty
                                    ? l10n.guardianNumbered(number)
                                    : name,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (isPrimary) _Tag(l10n.guardianPrincipalBadge),
                              if (isEmergencyContact)
                                _Tag(l10n.guardianEmergencyContactBadge),
                            ],
                          ),
                          Text(
                            [
                              relationshipLabel(l10n, value.relationshipType),
                              if (phone.isEmpty)
                                l10n.guardianPhoneNumberAbsent
                              else
                                PhoneNumberFormat.display(phone),
                            ].join(' · '),
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Tooltip(
                      message: l10n.guardianToggleCard,
                      child: Icon(
                        isExpanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              tooltip: l10n.guardianDeleteAction,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
            ),
        ],
      ),
    );
  }

  Widget _rank(bool done) => Container(
    width: AppDimensions.asstStepDot,
    height: AppDimensions.asstStepDot,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: done ? AppColors.asstStepDone : AppColors.bleuArdoise,
      shape: BoxShape.circle,
    ),
    child: done
        ? const Icon(
            Icons.check_rounded,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.textOnDark,
          )
        : Text(
            '$number',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
  );
}

/// « PRINCIPAL », « URGENCE » : petites capitales en chasse fixe.
class _Tag extends StatelessWidget {
  final String text;

  const _Tag(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: AppColors.orDoux.withValues(alpha: 0.16),
      borderRadius: AppRadius.brSm,
    ),
    child: Text(
      text.toUpperCase(),
      style: AppTextStyles.identifier.copyWith(
        fontSize: AppTypography.labelSmall.fontSize,
        color: AppColors.terreCuite,
      ),
    ),
  );
}
