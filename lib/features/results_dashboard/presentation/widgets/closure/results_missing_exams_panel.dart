import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes que la clôture refuserait, faute d'un examen : les noter, ou
/// déclarer le cours « sans examen ». Les autres classes se clôturent.
class ResultsMissingExamsPanel extends StatelessWidget {
  final List<ResultsMissingExams> classes;
  final void Function(ResultsMissingExams classe, ResultsMissingExam exam)?
  onDeclare;

  /// Les cours déjà déclarés « sans examen » : le geste annule.
  final bool declared;

  const ResultsMissingExamsPanel({
    super.key,
    required this.classes,
    this.onDeclare,
    this.declared = false,
  });

  Color get _ink => declared ? AppColors.textSecondary : AppColors.rdAlmostInk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: declared ? AppColors.rdSheet : AppColors.rdWarnSurface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: declared ? AppColors.border : AppColors.rdWarnLine,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.rdTilePad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              declared
                  ? l10n.rdExamsWaived
                  : l10n.rdExamsMissing(classes.length),
              style: AppTypography.resultsBannerControl.copyWith(color: _ink),
            ),
            for (final classe in classes) _classe(context, l10n, classe),
          ],
        ),
      ),
    );
  }

  Widget _classe(
    BuildContext context,
    AppLocalizations l10n,
    ResultsMissingExams classe,
  ) {
    final text = AppTypography.rdCardNote.copyWith(color: _ink);
    final declare = onDeclare;
    if (declare == null ||
        classe.cours.every((c) => c.periodeScolaireId == null)) {
      return Text(
        l10n.rdExamsMissingClass(
          classe.classe,
          classe.cours.map((c) => c.libelle).join(', '),
        ),
        style: text,
      );
    }
    return Column(
      children: [
        for (final exam in classe.cours)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.rdExamsMissingClass(classe.classe, exam.libelle),
                  style: text,
                ),
              ),
              if (exam.periodeScolaireId != null)
                TextButton(
                  onPressed: () => declare(classe, exam),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.bleuArdoise,
                    textStyle: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    minimumSize: Size(
                      0,
                      pointerTarget(context, AppDimensions.rdSplitHeight),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    declared ? l10n.rdExamRestore : l10n.rdNoExamAction,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
