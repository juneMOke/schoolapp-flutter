import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_list_item.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste des cours de l'étape (S11, D5) : groupée par domaine du
/// bulletin, avec le filtre « Tous / Incomplets ». Les cours arrivent en
/// cascade à chaque étape.
class CoteCourseList extends StatefulWidget {
  final List<CoteCourseDomain> domains;
  final int students;
  final String selectedId;

  /// « 3ème période ».
  final String stepName;

  /// Rejoue la cascade : l'étape.
  final Object replayKey;
  final ValueChanged<String> onSelected;

  const CoteCourseList({
    super.key,
    required this.domains,
    required this.students,
    required this.selectedId,
    required this.stepName,
    required this.replayKey,
    required this.onSelected,
  });

  @override
  State<CoteCourseList> createState() => _CoteCourseListState();
}

class _CoteCourseListState extends State<CoteCourseList> {
  bool _incompleteOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = [for (final d in widget.domains) ...d.items];
    final done = all.where((i) => i.completeFor(widget.students)).length;
    var index = 0;
    final rows = <Widget>[];
    for (final domain in widget.domains) {
      final items = [
        for (final i in domain.items)
          // Le cours ouvert reste, même complet : on ne perd pas sa place.
          if (!_incompleteOnly ||
              !i.completeFor(widget.students) ||
              i.cours.coursId == widget.selectedId)
            i,
      ];
      if (items.isEmpty) continue;
      rows.add(
        ResultsCascade(
          index: index++,
          replayKey: widget.replayKey,
          child: _DomainTitle(
            label: domain.label ?? l10n.coteCourseDomainOther,
            dot: domain.tone.ink,
          ),
        ),
      );
      for (final item in items) {
        rows.add(
          ResultsCascade(
            index: index++,
            replayKey: widget.replayKey,
            child: CoteCourseListItem(
              item: item,
              students: widget.students,
              selected: item.cours.coursId == widget.selectedId,
              onTap: () => widget.onSelected(item.cours.coursId),
            ),
          ),
        );
      }
    }
    return Container(
      decoration: ResultsPanel.decoration(
        radius: AppDimensions.rtbBannerRadius,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(stepName: widget.stepName),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.coteCourseListDone(done, all.length),
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: '\n${l10n.coteCourseListDoneLabel}'),
                  ],
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              ResultsSegmented<bool>(
                value: _incompleteOnly,
                options: [
                  (false, l10n.coteCourseFilterAll),
                  (true, l10n.coteCourseFilterIncomplete),
                ],
                onChanged: (v) => setState(() => _incompleteOnly = v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...rows,
          if (_incompleteOnly && done == all.length)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                l10n.coteCourseFilterEmpty,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String stepName;

  const _Header({required this.stepName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppDimensions.coteListIconTile,
          height: AppDimensions.coteListIconTile,
          decoration: BoxDecoration(
            color: AppColors.bleuArdoiseSoft,
            borderRadius: BorderRadius.circular(
              AppDimensions.coteListIconRadius,
            ),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            size: AppDimensions.detailMiniIconSize,
            color: AppColors.bleuProfond,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.coteCourseListTitle,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          l10n.coteCourseListSubtitle(stepName),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _DomainTitle extends StatelessWidget {
  final String label;
  final Color dot;

  const _DomainTitle({required this.label, required this.dot});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xs,
      AppSpacing.sm,
      AppSpacing.xs,
      AppSpacing.xs,
    ),
    child: Row(
      children: [
        Container(
          width: AppDimensions.coteListDot,
          height: AppDimensions.coteListDot,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
