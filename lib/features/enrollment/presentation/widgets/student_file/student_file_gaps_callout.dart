import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_info_band.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// T · Encadré « Dossier à compléter » (V6) : celui de la Fiche, avec un
/// bouton « Compléter : {manque} » par manque, qui mène à son étape (V9).
class StudentFileGapsCallout extends StatelessWidget {
  final List<DossierGap> gaps;

  /// `null` sans le droit de modifier : les manques restent dits, pas
  /// offerts (Q1).
  final ValueChanged<DossierGap>? onComplete;

  const StudentFileGapsCallout({
    super.key,
    required this.gaps,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = studentFileCalloutStyle();
    final onComplete = this.onComplete;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.terreCuiteSoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.terreCuite),
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l10n.studentFileGapsTitle,
                  style: text.copyWith(
                    color: AppColors.terreCuiteDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: l10n.studentFileGapsSentence(
                    DossierGapLabels.join(l10n, gaps),
                  ),
                ),
                if (gaps.contains(DossierGap.guardian))
                  TextSpan(text: ' ${l10n.studentFileGapsNoGuardian}'),
              ],
            ),
            style: text,
          ),
          if (onComplete != null)
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final gap in gaps)
                  StudentFileToCompleteTag(
                    label: l10n.studentFileCompleteGap(
                      DossierGapLabels.of(l10n, gap),
                    ),
                    onTap: () => onComplete(gap),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
