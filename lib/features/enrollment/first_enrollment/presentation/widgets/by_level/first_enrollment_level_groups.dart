import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La vue « Par classe » (F9) : un groupe repliable par niveau, avec son
/// nombre d'élèves, ses brouillons, ses dossiers à compléter, ses élèves
/// sans tuteur et le montant dû par devise. Fermés au départ s'il y a plus
/// de deux groupes. [body] rend les élèves d'un groupe ouvert.
class FirstEnrollmentLevelGroups extends StatefulWidget {
  final List<LevelGroup> groups;
  final bool seesFees;
  final Widget Function(LevelGroup group) body;

  const FirstEnrollmentLevelGroups({
    super.key,
    required this.groups,
    required this.seesFees,
    required this.body,
  });

  @override
  State<FirstEnrollmentLevelGroups> createState() =>
      _FirstEnrollmentLevelGroupsState();
}

class _FirstEnrollmentLevelGroupsState
    extends State<FirstEnrollmentLevelGroups> {
  late final Set<String?> _open = widget.groups.length > 2
      ? {}
      : {for (final g in widget.groups) g.levelId};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, group) in widget.groups.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        _group(context, group),
      ],
    ],
  );

  Widget _group(BuildContext context, LevelGroup group) {
    final l10n = AppLocalizations.of(context)!;
    final open = _open.contains(group.levelId);
    final name = group.levelName ?? l10n.feNoClassroom;
    final pills = <Widget>[
      if (group.drafts > 0)
        fePill(
          Icons.edit_outlined,
          l10n.feGroupDrafts(group.drafts),
          AppColors.bleuArdoise,
        ),
      if (group.incomplete > 0)
        fePill(
          Icons.error_outline_rounded,
          l10n.feGroupIncomplete(group.incomplete),
          AppColors.insOcre,
        ),
      if (group.withoutGuardian > 0)
        fePill(
          Icons.person_off_outlined,
          l10n.feGroupWithoutGuardian(group.withoutGuardian),
          AppColors.error,
        ),
      if (widget.seesFees)
        for (final e in group.remainingByCurrency.entries)
          if (e.value > 0)
            fePill(
              Icons.payments_outlined,
              l10n.feFeesDue(MoneyFormat.compact(Money(e.value, e.key))),
              AppColors.error,
            ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            label: l10n.feGroupToggle(name, group.rows.length),
            child: InkWell(
              borderRadius: AppRadius.brMd,
              onTap: () => setState(
                () => open
                    ? _open.remove(group.levelId)
                    : _open.add(group.levelId),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        AnimatedRotation(
                          turns: open ? 0.25 : 0,
                          duration: resultsMotion(context)
                              ? AppMotion.fast
                              : Duration.zero,
                          child: const Icon(Icons.chevron_right),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(name, style: AppTextStyles.bodyStrong),
                              Text(
                                [
                                  ?group.cycleName,
                                  l10n.feStudents(group.rows.length),
                                ].join(' · '),
                                style: AppTextStyles.caption,
                              ),
                              ...pills,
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
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: widget.body(group),
            ),
        ],
      ),
    );
  }
}
