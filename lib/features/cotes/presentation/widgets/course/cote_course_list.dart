import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_list_item.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours de l'étape, groupés par domaine du bulletin (R4). Ils arrivent en
/// cascade à chaque étape.
class CoteCourseList extends StatelessWidget {
  final List<CoteCourseDomain> domains;
  final int students;
  final String selectedId;

  /// Rejoue la cascade : l'étape.
  final Object replayKey;
  final ValueChanged<String> onSelected;

  const CoteCourseList({
    super.key,
    required this.domains,
    required this.students,
    required this.selectedId,
    required this.replayKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = [for (final d in domains) ...d.items];
    final done = all.where((i) => i.completeFor(students)).length;
    var index = 0;
    Widget enter(Widget child) =>
        ResultsCascade(index: index++, replayKey: replayKey, child: child);
    return Container(
      decoration: ResultsPanel.decoration(radius: AppDimensions.coteCardRadius),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.coteCourseListTitle,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$done ',
                        style: const TextStyle(
                          color: AppColors.vertSavane,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: l10n.coteCourseCompleteOf(all.length)),
                    ],
                  ),
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          for (final domain in domains) ...[
            enter(
              _DomainTitle(
                label: domain.label ?? l10n.coteCourseDomainOther,
                dot: domain.tone.ink,
              ),
            ),
            for (final item in domain.items)
              enter(
                CoteCourseListItem(
                  item: item,
                  students: students,
                  selected: item.cours.coursId == selectedId,
                  onTap: () => onSelected(item.cours.coursId),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Au téléphone, les cours en une rangée qui défile ; elle se place sur le
/// cours ouvert.
class CoteCourseStrip extends StatefulWidget {
  final List<CoteCourseDomain> domains;
  final int students;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteCourseStrip({
    super.key,
    required this.domains,
    required this.students,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  State<CoteCourseStrip> createState() => _CoteCourseStripState();
}

class _CoteCourseStripState extends State<CoteCourseStrip> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(covariant CoteCourseStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId) _reveal();
  }

  /// De côté seulement : la page ne bouge pas de haut en bas.
  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = _selected.currentContext;
    if (!mounted || target == null) return;
    final box = target.findRenderObject();
    if (box == null) return;
    Scrollable.maybeOf(
      target,
      axis: Axis.horizontal,
    )?.position.ensureVisible(box);
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Coupée à son cadre : sur tablette, elle passait par-dessus le menu.
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, item) in [
          for (final d in widget.domains) ...d.items,
        ].indexed)
          Padding(
            key: item.cours.coursId == widget.selectedId ? _selected : null,
            padding: EdgeInsetsDirectional.only(
              start: i == 0 ? 0 : AppSpacing.sm,
            ),
            child: CoteCourseListItem(
              item: item,
              students: widget.students,
              selected: item.cours.coursId == widget.selectedId,
              boxed: true,
              onTap: () => widget.onSelected(item.cours.coursId),
            ),
          ),
      ],
    ),
  );
}

class _DomainTitle extends StatelessWidget {
  final String label;
  final Color dot;

  const _DomainTitle({required this.label, required this.dot});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.tight,
      AppSpacing.md,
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
