import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « École › Primaire › 5ème primaire » : chaque cran au-dessus du périmètre
/// remonte d'un geste ; le dernier, en terre cuite, est où l'on est.
class ResultsBreadcrumb extends StatelessWidget {
  final ResultsScopeCatalog catalog;
  final ResultsQuestion question;
  final ValueChanged<ResultsQuestion> onAsk;

  const ResultsBreadcrumb({
    super.key,
    required this.catalog,
    required this.question,
    required this.onAsk,
  });

  String? _label(List<ResultsScopeItem> items, String? id) {
    for (final item in items) {
      if (item.id == id) return item.label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final path = catalog.pathOf(question);
    final crumbs = <(String, ResultsQuestion)>[
      (l10n.rtbCrumbSchool, question.withScope(ResultsScope.school, null)),
      if (path.cycleId != null)
        (
          _label(catalog.cycles, path.cycleId) ?? '…',
          question.withScope(ResultsScope.cycle, path.cycleId),
        ),
      if (path.levelId != null)
        (
          _label(catalog.levels, path.levelId) ?? '…',
          question.withScope(ResultsScope.level, path.levelId),
        ),
      if (path.classroomId != null)
        (
          _label(catalog.classrooms, path.classroomId) ?? '…',
          question.withScope(ResultsScope.classroom, path.classroomId),
        ),
    ];
    return Semantics(
      container: true,
      label: l10n.rtbCrumbLabel,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, (label, target)) in crumbs.indexed) ...[
            if (i > 0)
              const Icon(
                Icons.chevron_right,
                size: AppDimensions.spacingM,
                color: AppColors.textMuted,
              ),
            if (i == crumbs.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingXS,
                ),
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.terreCuite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              TextButton(
                onPressed: () => onAsk(target),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingXS,
                  ),
                  foregroundColor: AppColors.bleuArdoise,
                  textStyle: AppTextStyles.caption.copyWith(
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: Text(label),
              ),
          ],
        ],
      ),
    );
  }
}
