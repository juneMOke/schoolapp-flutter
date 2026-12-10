import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avatar et nom sur deux lignes : « NOM POST-NOM », puis « Prénom · Fille »
/// (ou la mention, sur une carte).
class ClassResultsStudentName extends StatelessWidget {
  final ClassResultsIdentity identity;

  /// Remplace « Prénom · genre » en seconde ligne (carte : la mention).
  final String? second;
  final Color? secondColor;

  const ClassResultsStudentName({
    super.key,
    required this.identity,
    this.second,
    this.secondColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gender = ClassResultsFormat.gender(l10n, identity.genre);
    final line2 =
        second ?? [identity.prenom, gender].whereType<String>().join(' · ');
    return Row(
      children: [
        PersonAvatar(
          firstName: identity.prenom ?? '',
          lastName: identity.nom,
          personId: identity.studentId,
          studentPhotoOf: identity.studentId,
          size: AppDimensions.rclAvatar,
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                identity.family,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (line2.isNotEmpty)
                Text(
                  line2,
                  style: AppTextStyles.caption.copyWith(
                    color: secondColor ?? AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
