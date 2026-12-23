import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_text.dart';

/// L'élève d'une ligne : pastille, « Nom Post-nom Prénom » avec la frappe
/// surlignée, puis [meta] (matricule, ou « classe · matricule »).
class CashierIdentity extends StatelessWidget {
  final CashierStudent student;
  final String? meta;

  /// La frappe à surligner dans le nom (saisie assistée).
  final String query;

  /// Le matricule en chasse fixe (liste) ou en texte courant (suggestion).
  final bool monoMeta;

  const CashierIdentity({
    super.key,
    required this.student,
    required this.meta,
    this.query = '',
    this.monoMeta = true,
  });

  @override
  Widget build(BuildContext context) {
    final name = CashierText.fullName(student);
    final base = AppTypography.finance.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
    );
    final meta = this.meta;
    return Row(
      children: [
        PersonAvatar(
          firstName: student.firstName,
          lastName: student.lastName,
          personId: student.studentId,
          size: AppDimensions.finBillRowAvatar,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    for (final (text, hit) in CashierText.highlight(
                      name,
                      query,
                    ))
                      TextSpan(
                        text: text,
                        style: hit
                            ? const TextStyle(
                                backgroundColor: AppColors.finBillMatchWash,
                              )
                            : null,
                      ),
                  ],
                ),
                style: base,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (meta != null)
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (monoMeta
                              ? AppTextStyles.identifier.copyWith(
                                  fontSize: AppTypography.labelSmall.fontSize,
                                )
                              : AppTypography.bodySmall)
                          .copyWith(color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
