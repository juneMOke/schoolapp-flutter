import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À surveiller » (spec §4.7) : ce qui demande une action — élèves sous
/// le seuil, en baisse de 10 points ou plus, cours les plus faibles, classes
/// en retard de saisie. Une ligne n'apparaît que si le serveur la donne.
class ResultsWatchList extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ValueChanged<ResultsStudentFilter> onStudents;
  final VoidCallback? onClosure;

  const ResultsWatchList({
    super.key,
    required this.dashboard,
    required this.onStudents,
    this.onClosure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final watch = dashboard.aSurveiller;
    final header = dashboard.entete;
    final ranked = header.elevesClasses;
    final dropping = watch.enBaisse;
    final saisieCode = header.saisieCibleKey == null
        ? null
        : dashboard.caseOf(header.saisieCibleKey!)?.code;
    final items = <Widget>[
      _Item(
        icon: Icons.warning_amber_rounded,
        ink: AppColors.rtbDownInk,
        soft: AppColors.rtbDownSoft,
        count: watch.sousSeuil,
        title: l10n.rtbWatchBelow(header.seuil),
        text: ranked == 0
            ? '—'
            : l10n.rtbWatchBelowText(
                ResultsFormat.whole(100 * watch.sousSeuil / ranked),
                header.cibleLibelle,
              ),
        action: watch.sousSeuil > 0 ? l10n.rtbSeeStudents : null,
        onAction: () => onStudents(ResultsStudentFilter.belowThreshold),
      ),
      if (dropping != null)
        _Item(
          icon: Icons.trending_down,
          ink: AppColors.rtbGoldInk,
          soft: AppColors.rtbCurrentSoft,
          count: dropping,
          title: l10n.rtbWatchDropping,
          text: dropping == 0
              ? l10n.rtbWatchDroppingNone(watch.depuis ?? '—')
              : l10n.rtbWatchDroppingText(watch.depuis ?? '—'),
          action: dropping > 0 ? l10n.rtbSeeStudents : null,
          onAction: () => onStudents(ResultsStudentFilter.dropping),
        ),
      if (watch.coursFaibles.isNotEmpty)
        _Item(
          icon: Icons.menu_book_outlined,
          ink: AppColors.rtbPlum,
          soft: AppColors.rtbPlumSoft,
          title: l10n.rtbWatchWeakCourses,
          text: watch.coursFaibles
              .map(
                (c) => l10n.rtbWatchCourse(
                  c.libelle,
                  ResultsFormat.whole(c.moyenne),
                ),
              )
              .join(' · '),
        ),
      if (watch.classesEnRetard.isNotEmpty)
        _Item(
          icon: Icons.edit_outlined,
          ink: AppColors.bleuArdoise,
          soft: AppColors.surfaceAlt,
          count: watch.classesEnRetard.length,
          title: saisieCode == null
              ? l10n.rtbWatchLate
              : l10n.rtbWatchLateIn(saisieCode),
          text:
              watch.classesEnRetard
                  .take(5)
                  .map(
                    (c) => l10n.rtbWatchCourse(
                      c.classe,
                      ResultsFormat.whole(c.saisiePercent),
                    ),
                  )
                  .join(' · ') +
              (watch.classesEnRetard.length > 5 ? '…' : ''),
          action: onClosure == null ? null : l10n.rtbSeeClosure,
          onAction: onClosure,
        ),
    ];
    return Column(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const Divider(height: AppDimensions.spacingL),
          item,
        ],
      ],
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final Color soft;
  final int? count;
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  const _Item({
    required this.icon,
    required this.ink,
    required this.soft,
    this.count,
    required this.title,
    required this.text,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final button = action == null || onAction == null
        ? null
        : OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              foregroundColor: AppColors.bleuProfond,
            ),
            child: Text(action!),
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppDimensions.rtbWatchIcon,
          height: AppDimensions.rtbWatchIcon,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          ),
          child: Icon(
            icon,
            color: ink,
            size: AppDimensions.spacingM + AppDimensions.spacingXS,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingM - AppDimensions.spacingXS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (count != null)
                    Text(
                      '$count',
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXS),
              Text(
                text,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (button != null) ...[
                const SizedBox(height: AppDimensions.spacingS),
                button,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
