import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pastille teintée de la liste (Complet, Sans tuteur, 75 $ dus…).
EteeloTonePill fePill(
  IconData icon,
  String label,
  Color ink, {
  int maxLines = 1,
}) => EteeloTonePill(
  icon: icon,
  label: label,
  ink: ink,
  soft: DashboardTones.teinte(ink, feSoftPercent),
  maxLines: maxLines,
);

/// Le matricule à chasse fixe dans sa pastille grise, toujours en entier
/// (il revient à la ligne sur ses tirets plutôt que d'être coupé) ; « — »
/// sans matricule (brouillon, pas encore envoyé : U4).
class FeMatricule extends StatelessWidget {
  final FirstEnrollmentRow row;
  const FeMatricule({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final value = row.displayMatricule;
    final style = AppTextStyles.identifier.copyWith(
      color: AppColors.textPrimary,
    );
    if (value == null) return Text('—', style: style);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.codeChipSurface,
        borderRadius: BorderRadius.circular(
          AppDimensions.filterNavRowRadius / 2,
        ),
        border: Border.all(color: AppColors.codeChipBorder),
      ),
      child: Text(value, style: style),
    );
  }
}

/// Avatar, « NOM POST-NOM » en gras puis le « Prénom » (règle commune,
/// [PersonNameFormat]) — ou « prénom à compléter » en ocre italique — et la
/// ligne [meta], précédée de la [classroom] en gras quand elle n'a pas sa
/// colonne (R14). Deux lignes au plus chacun plutôt qu'un nom coupé (Q18).
/// Estompé si désactivé.
class FeIdentity extends StatelessWidget {
  final FirstEnrollmentRow row;
  final String meta;
  final String? classroom;

  const FeIdentity({
    super.key,
    required this.row,
    required this.meta,
    this.classroom,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strong = AppTypography.labelLarge.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    );
    final first = PersonNameFormat.given(row.firstName);
    final name = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: PersonNameFormat.family(
              lastName: row.lastName,
              surname: row.surname,
            ),
            style: strong,
          ),
          const TextSpan(text: ' '),
          first.isEmpty
              ? TextSpan(
                  text: l10n.feFirstNameMissing,
                  style: strong.copyWith(
                    color: AppColors.insOcre,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                  ),
                )
              : TextSpan(
                  text: first,
                  style: strong.copyWith(fontWeight: FontWeight.w400),
                ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final classroom = this.classroom;
    return Opacity(
      opacity: row.isSuspended ? AppDimensions.feDimmed : 1,
      child: Row(
        children: [
          PersonAvatar(
            firstName: row.firstName,
            lastName: row.lastName,
            personId: row.studentId,
            studentPhotoOf: row.studentId,
            size: AppDimensions.feAvatar,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                Text.rich(
                  TextSpan(
                    children: [
                      if (classroom != null) ...[
                        TextSpan(
                          text: classroom,
                          style: muted.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: ' · '),
                      ],
                      TextSpan(text: meta),
                    ],
                  ),
                  style: muted,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Le tuteur principal et son numéro, ou « Sans tuteur » en rouge (R3).
class FeGuardian extends StatelessWidget {
  final FirstEnrollmentRow row;
  const FeGuardian({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = row.guardianName;
    final phone = row.guardianPhone;
    if (row.isWithoutGuardian || name == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: row.isWithoutGuardian
            ? fePill(
                Icons.person_off_outlined,
                l10n.insTdbGuardianWithout,
                AppColors.error,
              )
            : const SizedBox.shrink(),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (phone != null)
          Text(
            PhoneNumberFormat.display(phone),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
            maxLines: 1,
          ),
      ],
    );
  }
}
