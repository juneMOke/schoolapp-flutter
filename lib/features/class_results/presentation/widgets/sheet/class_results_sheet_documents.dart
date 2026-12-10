import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois boutons de documents (I12) : Bulletin (bleu nuit), Feuille
/// d'évolution, Corriger dans la Saisie tant que l'étape est ouverte.
class ClassResultsSheetDocuments extends StatelessWidget {
  final ClassResultsSheet sheet;
  final ClassResultsDocumentKind? busy;
  final VoidCallback? onOpenEntry;

  const ClassResultsSheetDocuments({
    super.key,
    required this.sheet,
    required this.busy,
    this.onOpenEntry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final documents = context.read<ClassResultsDocumentsCubit>();
    final header = sheet.entete;
    final studentId = sheet.eleve.identite.studentId;
    return Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingS,
      children: [
        _DocButton(
          icon: Icons.assignment_outlined,
          label: l10n.rclSheetBulletin,
          hint: l10n.rclSheetBulletinHint,
          dark: true,
          busy: busy == ClassResultsDocumentKind.bulletin,
          onTap: busy != null
              ? null
              : () => unawaited(
                  documents.bulletin(
                    header.classroomId,
                    studentId,
                    header.cibleKey,
                    studentName: sheet.eleve.identite.fullName,
                  ),
                ),
        ),
        _DocButton(
          icon: Icons.trending_up,
          label: l10n.rclSheetEvolution,
          hint: l10n.rclSheetEvolutionHint,
          busy: busy == ClassResultsDocumentKind.evolution,
          onTap: busy != null
              ? null
              : () => unawaited(
                  documents.evolution(
                    header.classroomId,
                    studentId,
                    studentName: sheet.eleve.identite.fullName,
                  ),
                ),
        ),
        if (onOpenEntry != null)
          _DocButton(
            icon: Icons.edit_outlined,
            label: l10n.rclSheetCorrect,
            hint: l10n.rclSheetCorrectHint,
            onTap: onOpenEntry,
          ),
      ],
    );
  }
}

class _DocButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final bool dark;
  final bool busy;
  final VoidCallback? onTap;

  const _DocButton({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.dark = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = dark ? AppColors.surfaceRaised : AppColors.bleuProfond;
    return ResultsLift(
      radius: AppDimensions.rtbCellRadius,
      child: Semantics(
        button: true,
        label: busy ? l10n.rclDocumentPreparing : '$label. $hint',
        excludeSemantics: true,
        child: Material(
          color: dark ? AppColors.bleuProfond : AppColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            side: dark
                ? BorderSide.none
                : const BorderSide(color: AppColors.rtbCellBorder),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.rclDocButtonMinWidth,
                minHeight:
                    AppDimensions.rtbPillHeight + AppDimensions.spacingXS,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingM,
                  vertical: AppDimensions.spacingS,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (busy)
                      SizedBox.square(
                        dimension: AppDimensions.detailHeaderIconSize,
                        child: CircularProgressIndicator(
                          strokeWidth: AppDimensions.rtbLegendBorder,
                          color: ink,
                        ),
                      )
                    else
                      Icon(icon, color: dark ? AppColors.orDoux : ink),
                    const SizedBox(width: AppDimensions.spacingS),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: AppTextStyles.action.copyWith(color: ink),
                          ),
                          Text(
                            busy ? l10n.rclDocumentPreparing : hint,
                            style: AppTextStyles.caption.copyWith(
                              color: dark
                                  ? AppColors.surfaceAlt
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
