import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_landmarks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les repères (C15) : un élève ouvre sa fiche, un cours la vue Par cours.
class ClassResultsLandmarksPanel extends StatelessWidget {
  final ClassResults results;
  final ValueChanged<String> onStudent;
  final VoidCallback onCourses;

  const ClassResultsLandmarksPanel({
    super.key,
    required this.results,
    required this.onStudent,
    required this.onCourses,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marks = ClassResultsLandmarks.of(results);
    final seuil = results.entete.seuil;
    final versus = results.entete.comparaison?.code ?? '';
    String pct(double v) => ClassResultsFormat.percent(l10n, v);
    String pts(double v) => ResultsFormat.delta(l10n, v);
    final rows = <Widget>[
      if (marks.best case final m?)
        _student(
          l10n.rclLandmarkBest,
          m,
          pct(m.value),
          Icons.workspace_premium_outlined,
          AppColors.rtbGoldInk,
        ),
      if (marks.lowest case final m?)
        _student(
          l10n.rclLandmarkLowest,
          m,
          pct(m.value),
          Icons.support_outlined,
          ResultsFormat.tone(m.value, seuil),
        ),
      if (marks.rise case final m?)
        _student(
          l10n.rclLandmarkRise(versus),
          m,
          pts(m.value),
          Icons.trending_up,
          AppColors.rtbUpInk,
        ),
      if (marks.drop case final m?)
        _student(
          l10n.rclLandmarkDrop(versus),
          m,
          pts(m.value),
          Icons.error_outline,
          AppColors.rtbDownInk,
        ),
      if (marks.bestCourse case final m?)
        _course(
          l10n.rclLandmarkBestCourse,
          m.course!.libelle,
          pct(m.value),
          Icons.menu_book_outlined,
          AppColors.bleuArdoise,
        ),
      if (marks.weakestCourse case final m?)
        _course(
          l10n.rclLandmarkWeakCourse,
          m.course!.sousLaMoitie > 0
              ? '${m.course!.libelle} · ${l10n.rclUnderHalf(m.course!.sousLaMoitie)}'
              : m.course!.libelle,
          pct(m.value),
          Icons.warning_amber_rounded,
          AppColors.rtbGoldInk,
        ),
    ];
    return ResultsPanel(
      icon: Icons.checklist_rtl,
      tone: AppColors.rtbDownInk,
      toneSoft: AppColors.rtbDownSoft,
      title: l10n.rclLandmarksTitle,
      subtitle: results.entete.cibleLibelle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const Divider(height: AppDimensions.rtbDivider),
            row,
          ],
        ],
      ),
    );
  }

  Widget _student(
    String label,
    ClassResultsLandmark m,
    String value,
    IconData icon,
    Color tone,
  ) => _LandmarkRow(
    label: label,
    name: m.student!.identite.fullName,
    value: value,
    icon: icon,
    tone: tone,
    onTap: () => onStudent(m.student!.studentId),
  );

  Widget _course(
    String label,
    String name,
    String value,
    IconData icon,
    Color tone,
  ) => _LandmarkRow(
    label: label,
    name: name,
    value: value,
    icon: icon,
    tone: tone,
    onTap: onCourses,
  );
}

/// Une ligne : icône teintée, libellé, nom, valeur, chevron qui glisse au
/// survol.
class _LandmarkRow extends StatelessWidget {
  final String label;
  final String name;
  final String value;
  final IconData icon;
  final Color tone;
  final VoidCallback onTap;

  const _LandmarkRow({
    required this.label,
    required this.name,
    required this.value,
    required this.icon,
    required this.tone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return ResultsHover(
      builder: (context, hovered) => Semantics(
        button: true,
        label: '$label, $name, $value',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: motion ? AppMotion.fast : Duration.zero,
            color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.rtbPillHeight + AppDimensions.spacingS,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingXS,
              vertical: AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.rclLandmarkIcon,
                  height: AppDimensions.rclLandmarkIcon,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.rtbCellRadius,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: AppDimensions.detailMiniIconSize + 2,
                    color: tone,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        name,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Text(
                  value,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tone,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                AnimatedSlide(
                  duration: motion ? AppMotion.fast : Duration.zero,
                  offset: Offset(hovered ? 0.15 : 0, 0),
                  child: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
