import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 4 points à traiter », les deux premiers, et combien d'autres. Rien à
/// traiter se dit aussi : une case vide laisserait un doute.
class SchoolCardIssues extends StatelessWidget {
  static const int _shown = 2;

  final List<SchoolIssue> issues;

  const SchoolCardIssues({super.key, required this.issues});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = SchoolTone.ofIssues(issues);
    final more = issues.length - _shown;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tone.soft.withValues(alpha: 0.6),
          AppColors.surfaceRaised,
        ),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.fill.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.fill,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    issues.isEmpty
                        ? l10n.msNothingTodo
                        : l10n.msTodo(issues.length),
                    style: AppTextStyles.action.copyWith(
                      fontSize: 13.5,
                      color: tone.ink,
                    ),
                  ),
                ),
              ],
            ),
            for (final issue in issues.take(_shown))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        SchoolTexts.issueIcon(issue.code),
                        size: 14,
                        color: AppColors.textMutedAa,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        SchoolTexts.issue(issue, l10n),
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (more > 0)
              Padding(
                padding: const EdgeInsets.only(left: 21, top: 3),
                child: Text(
                  l10n.msMore(more),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
